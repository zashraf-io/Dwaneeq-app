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

typedef SuggestedRate = ({Rate rate, RateSource source});

final class RateActions {
  const RateActions(this._context);

  /// How old a saved rate can be and still serve as an estimate.
  static const _estimateDays = 3;

  final ActionContext _context;
  LocalDatabase get _db => _context.database;

  /// The value of one [currency] in base currency on [date]: that day's market
  /// rate, or a recent one as an estimate. Null means the user must be asked.
  Future<SuggestedRate?> suggest(Currency currency, CalendarDate date) async {
    final base = await _context.baseCurrency();
    final first = date.addDays(-_estimateDays);
    final rows =
        await (_db.select(_db.exchangeRates)..where(
              (row) =>
                  row.rateOn.isBetweenValues('$first', '$date') &
                  row.currency.isIn([currency.code, base.code]),
            ))
            .get();
    final perUsd = {for (final row in rows) (row.rateOn, row.currency): row};
    for (var day = date; day >= first; day = day.addDays(-1)) {
      Rate? on(Currency currency) =>
          currency == Currency.usd ? Rate.one : perUsd[(day, currency)]?.perUsd;
      final (from, to) = (on(currency), on(base));
      if (from == null || to == null) continue;
      return (
        rate: Rate.between(from: from, to: to),
        source: day == date ? RateSource.market : RateSource.estimate,
      );
    }
    return null;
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

    final estimated = _db.select(_db.entries)
      ..where(
        (row) =>
            row.rateSource.equalsValue(RateSource.estimate) &
            row.deletedAt.isNull(),
      );
    final entries = (await estimated.get()).map(entryOf).toList();
    final byId = {for (final entry in entries) entry.id: entry};
    for (final entry in entries) {
      // A linked refund has the same rate as its purchase.
      final priced = byId[entry.refundOfId] ?? entry;
      final found = await suggest(priced.amount.currency, priced.occurredOn);
      if (found == null || found.source != RateSource.market) continue;
      await _replace(change, entry, found);
    }
  });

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
