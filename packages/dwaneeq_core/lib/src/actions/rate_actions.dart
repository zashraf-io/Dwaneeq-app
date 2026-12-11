import 'package:drift/drift.dart';

import '../data/changes.dart';
import '../data/database.dart';
import '../data/reader.dart';
import '../domain/calendar_date.dart';
import '../domain/models.dart';
import '../domain/money.dart';
import 'context.dart';

/// One currency on one day, as units per US dollar.
final class MarketRate {
  const MarketRate(this.date, this.currency, this.perUsd);

  final CalendarDate date;
  final Currency currency;
  final Rate perUsd;
}

typedef SuggestedRate = ({Rate rate, RateSource source, CalendarDate date});

final class RateActions {
  const RateActions(this._context);

  final ActionContext _context;
  LocalDatabase get _db => _context.database;

  /// The value of one [currency] in base currency on [date]: that day's market
  /// rate, or the nearest saved one as an estimate, with the day it is from.
  /// Null only if no rate was ever saved.
  ///
  /// [base] is needed only before the first setup.
  Future<SuggestedRate?> suggest(
    Currency currency,
    CalendarDate date, {
    Currency? base,
  }) async {
    final to = base ?? await _context.baseCurrency();
    // Every rate is stored against the dollar, which has no row of its own.
    final needed = {
      for (final each in [currency, to])
        if (each != Currency.usd) each,
    };
    if (needed.isEmpty || currency == to) {
      return (rate: Rate.one, source: RateSource.market, date: date);
    }
    final days = _db.exchangeRates.rateOn;
    Future<CalendarDate?> nearest(
      Expression<bool> side,
      OrderingMode mode,
    ) async {
      final query = _db.selectOnly(_db.exchangeRates)
        ..addColumns([days])
        ..where(
          side &
              _db.exchangeRates.currency.isIn([for (final c in needed) c.code]),
        )
        ..groupBy([days], having: countAll().equals(needed.length))
        ..orderBy([OrderingTerm(expression: days, mode: mode)])
        ..limit(1);
      final row = await query.getSingleOrNull();
      return row?.readWithConverter<CalendarDate, String>(days);
    }

    final day =
        await nearest(days.isSmallerOrEqualValue('$date'), OrderingMode.desc) ??
        await nearest(days.isBiggerThanValue('$date'), OrderingMode.asc);
    if (day == null) return null;
    final rows = await (_db.select(
      _db.exchangeRates,
    )..where((row) => row.rateOn.equalsValue(day))).get();
    final perUsd = {
      Currency.usd: Rate.one,
      for (final row in rows) row.currency: row.perUsd,
    };
    return (
      rate: Rate.between(from: perUsd[currency]!, to: perUsd[to]!),
      source: day == date ? RateSource.market : RateSource.estimate,
      date: day,
    );
  }

  Future<bool> hasDay(CalendarDate date) async {
    final rows = _db.select(_db.exchangeRates)
      ..where((row) => row.rateOn.equalsValue(date))
      ..limit(1);
    return (await rows.get()).isNotEmpty;
  }

  /// The days whose own rate is missing: those of estimated entries, oldest
  /// first.
  Future<List<CalendarDate>> missingDays() async {
    final days = {for (final entry in await _estimated()) entry.$2.occurredOn};
    return days.toList()..sort();
  }

  /// Stores rates that came from the server. Entries that were saved with an
  /// estimate get their own day's rate, once. No other entry changes.
  Future<void> save(List<MarketRate> rates) => _context.change((change) async {
    for (final rate in rates) {
      await _db
          .into(_db.exchangeRates)
          .insertOnConflictUpdate(
            ExchangeRatesCompanion.insert(
              rateOn: rate.date,
              currency: rate.currency,
              perUsd: rate.perUsd,
            ),
          );
    }

    for (final (entry, priced) in await _estimated()) {
      final found = await suggest(priced.amount.currency, priced.occurredOn);
      if (found == null || found.source != RateSource.market) continue;
      await _replace(change, entry, found);
    }
  });

  /// Entries saved with an estimate, each with the entry that decides its day:
  /// a linked refund has the same rate as its purchase.
  Future<List<(Entry, Entry)>> _estimated() async {
    final query = _db.select(_db.entries)
      ..where(
        (row) =>
            row.rateSource.equalsValue(RateSource.estimate) &
            row.deletedAt.isNull(),
      );
    final entries = (await query.get()).map(entryOf).toList();
    final byId = {for (final entry in entries) entry.id: entry};
    return [
      for (final entry in entries) (entry, byId[entry.refundOfId] ?? entry),
    ];
  }

  Future<void> _replace(Change change, Entry entry, SuggestedRate found) async {
    final base = entry.base == null
        ? null
        : found.rate.convert(entry.amount, await _context.baseCurrency());
    await change.update(
      _db.entries,
      entry.id,
      EntriesCompanion(
        rate: Value(found.rate),
        rateSource: Value(found.source),
        baseMinor: Value(base?.minor),
      ),
    );
  }
}
