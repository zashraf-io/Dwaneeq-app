import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ledger.dart';

/// Gets every currency's rate on one day. Null if it cannot be reached or has
/// nothing for that day.
typedef RateSourceOfDay = Future<List<MarketRate>?> Function(CalendarDate date);

final rateSourceProvider = Provider<RateSourceOfDay>((ref) => downloadRates);

final rateKeeperProvider = Provider<RateKeeper>(
  (ref) => RateKeeper(
    ref.watch(actionsProvider).rates,
    ref.watch(rateSourceProvider),
    ref.watch(clockProvider),
  ),
);

final latestRatesProvider = StreamProvider<LatestRates?>(
  (ref) => ref.watch(actionsProvider).read.latestRates.watch(),
);

typedef RateQuestion = ({Currency currency, Currency base, CalendarDate date});

/// [isFinal] is false while the day's own rate is still being looked for.
typedef RateAnswer = ({SuggestedRate? found, bool isFinal});

/// The rate an entry would get: first from the saved ones, then that day's own
/// once it is downloaded.
final rateForProvider = StreamProvider.autoDispose
    .family<RateAnswer, RateQuestion>((ref, question) async* {
      final keeper = ref.watch(rateKeeperProvider);
      final rates = ref.watch(actionsProvider).rates;
      Future<SuggestedRate?> saved() =>
          rates.suggest(question.currency, question.date, base: question.base);
      final first = await saved();
      final isKnown = first?.source == RateSource.market;
      yield (found: first, isFinal: isKnown);
      if (isKnown) return;
      await keeper.ensure(question.date);
      yield (found: await saved(), isFinal: true);
    });

/// Keeps the saved rates complete without being asked.
final class RateKeeper {
  RateKeeper(this._rates, this._source, this._now);

  final RateActions _rates;
  final RateSourceOfDay _source;
  final DateTime Function() _now;
  final _running = <CalendarDate, Future<bool>>{};

  /// Gets today's rates, and those of days whose entries have an estimate.
  /// Returns whether today's are up to date.
  Future<bool> refresh() async {
    final today = CalendarDate.fromLocal(_now());
    if (!await ensure(today)) return false;
    for (final day in await _rates.missingDays()) {
      if (day != today) await ensure(day);
    }
    return true;
  }

  /// Makes sure that the rates of [date] are saved, if they exist.
  Future<bool> ensure(CalendarDate date) =>
      _running[date] ??= _ensure(date).whenComplete(() {
        // Returning the removed future would make it wait for itself.
        _running.remove(date);
      });

  Future<bool> _ensure(CalendarDate date) async {
    if (await _rates.hasDay(date)) return true;
    final found = await _source(date);
    if (found != null) {
      await _rates.save(found);
      return true;
    }
    // Today's rates appear some hours after midnight.
    final yesterday = CalendarDate.fromLocal(_now()).addDays(-1);
    return date > yesterday && await ensure(yesterday);
  }
}

/// Free daily rates that need no account. The request holds only the day.
/// https://github.com/fawazahmed0/exchange-api
Future<List<MarketRate>?> downloadRates(CalendarDate date) async {
  for (final address in [
    'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@$date'
        '/v1/currencies/usd.min.json',
    'https://$date.currency-api.pages.dev/v1/currencies/usd.min.json',
  ]) {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final text = await Future(() async {
        final request = await client.getUrl(Uri.parse(address));
        final response = await request.close();
        if (response.statusCode != HttpStatus.ok) return null;
        return utf8.decodeStream(response);
      }).timeout(const Duration(seconds: 12));
      final rates = text == null ? null : readRates(text, date);
      if (rates != null) return rates;
    } on Exception {
      // No connection, or not a readable answer. The other address is tried.
    } finally {
      client.close(force: true);
    }
  }
  return null;
}

/// Reads an answer such as `{"date": "2026-03-10", "usd": {"egp": 50.1}}`.
/// Null unless it is for [date] and has every currency.
List<MarketRate>? readRates(String text, CalendarDate date) {
  final Object? answer;
  try {
    answer = jsonDecode(text);
  } on FormatException {
    return null;
  }
  if (answer is! Map || answer['date'] != '$date') return null;
  final perUsd = answer['usd'];
  if (perUsd is! Map) return null;
  final rates = <MarketRate>[];
  for (final currency in Currency.all) {
    if (currency == Currency.usd) continue;
    final value = perUsd[currency.code.toLowerCase()];
    if (value is! num || !value.isFinite || value <= 0) return null;
    rates.add(MarketRate(date, currency, Rate.parse(value.toStringAsFixed(8))));
  }
  return rates;
}
