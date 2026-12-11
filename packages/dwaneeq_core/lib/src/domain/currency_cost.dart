import 'balances.dart';
import 'calendar_date.dart';
import 'models.dart';
import 'money.dart';

/// How much of a foreign currency the user has, and what it cost.
///
/// [held] includes money lent to people and excludes money owed to them, so it
/// can be negative after converting borrowed money. [cost] is then negative
/// too: it is what the borrowed money was sold for.
final class CurrencyPosition {
  const CurrencyPosition(this.held, this.cost);

  final Money held;
  final Money cost;
}

/// Profit (or loss, if negative) from a change in the exchange rate.
final class ExchangeGain {
  const ExchangeGain(this.entryId, this.date, this.currency, this.amount);

  final String entryId;
  final CalendarDate date;
  final Currency currency;

  /// In base currency.
  final Money amount;
}

final class CurrencyCosts {
  const CurrencyCosts(this.positions, this.gains);

  final Map<Currency, CurrencyPosition> positions;
  final List<ExchangeGain> gains;
}

/// Follows every foreign currency through [entries] at its average cost.
CurrencyCosts calculateCurrencyCosts({
  required Iterable<Wallet> wallets,
  required Iterable<Entry> entries,
  required Currency baseCurrency,
}) {
  final walletsById = {for (final wallet in wallets) wallet.id: wallet};
  final running = <Currency, _Position>{};
  final gains = <ExchangeGain>[];
  _Position position(Currency c) => running.putIfAbsent(c, _Position.new);

  final openings =
      walletsById.values
          .where((w) => w.currency != baseCurrency && !w.opening.isZero)
          .toList()
        ..sort((a, b) => a.openingDate.compareTo(b.openingDate));
  var nextOpening = 0;
  void openWalletsUntil(CalendarDate? date) {
    while (nextOpening < openings.length &&
        (date == null || openings[nextOpening].openingDate <= date)) {
      final wallet = openings[nextOpening++];
      final rate = wallet.openingRate;
      if (rate == null) {
        throw StateError('Wallet ${wallet.id} needs an opening rate');
      }
      position(wallet.currency).change(
        wallet.opening.minor,
        rate.convert(wallet.opening, baseCurrency).minor,
      );
    }
  }

  void change(Entry entry, Currency currency, int amount, int value) {
    final gain = position(currency).change(amount, value);
    if (gain == 0) return;
    gains.add(
      ExchangeGain(
        entry.id,
        entry.occurredOn,
        currency,
        Money(gain, baseCurrency),
      ),
    );
  }

  for (final entry in entries.toList()..sort(Entry.byTime)) {
    openWalletsUntil(entry.occurredOn);
    final kind = entry.kind;
    final from = entry.amount;
    final isCounted =
        kind.isForgiveness ||
        countsInWallet(entry, walletsById[entry.walletId]);

    if (kind == EntryKind.transfer) {
      final to = entry.toAmount;
      if (to == null || to.currency == from.currency) continue;
      final isDestinationCounted = countsInWallet(
        entry,
        walletsById[entry.toWalletId],
      );
      final int value;
      if (from.currency == baseCurrency) {
        value = from.minor;
      } else if (to.currency == baseCurrency) {
        value = to.minor;
      } else if (isCounted) {
        // The cost moves to the new currency, so this step has no gain.
        value = position(
          from.currency,
        ).removeAtCost(from.minor, _baseOf(entry));
      } else {
        value = _baseOf(entry);
      }
      if (to.currency == baseCurrency && isCounted) {
        change(entry, from.currency, -from.minor, -value);
      }
      if (to.currency != baseCurrency && isDestinationCounted) {
        change(entry, to.currency, to.minor, value);
      }
      continue;
    }

    // Debts move money between a wallet and a person. The user's position in
    // the currency stays the same.
    if (kind == EntryKind.given || kind == EntryKind.received) continue;
    if (from.currency == baseCurrency || !isCounted) continue;
    final sign = kind.isForgiveness ? kind.personSign : kind.walletSign;
    change(entry, from.currency, sign * from.minor, sign * _baseOf(entry));
  }
  openWalletsUntil(null);

  return CurrencyCosts({
    for (final MapEntry(key: currency, value: p) in running.entries)
      currency: CurrencyPosition(
        Money(p.held, currency),
        Money(p.cost, baseCurrency),
      ),
  }, gains);
}

int _baseOf(Entry entry) =>
    entry.base?.minor ??
    (throw StateError('Entry ${entry.id} needs a base value'));

/// An amount and its cost, which always have the same sign.
class _Position {
  int held = 0;
  int cost = 0;

  /// Adds (or removes, if negative) [amount] worth [value] and returns the
  /// gain from the part that reduces what was there.
  int change(int amount, int value) {
    final reducesPosition = held != 0 && held.sign != amount.sign;
    if (!reducesPosition) {
      held += amount;
      cost += value;
      return 0;
    }
    final closed = amount.abs() < held.abs() ? amount.abs() : held.abs();
    final closedCost = proportion(cost, closed, held.abs());
    final closedValue = proportion(value, closed, amount.abs());
    final gain = -(closedCost + closedValue);
    held += amount;
    cost += value + gain;
    return gain;
  }

  /// Removes [amount] without any gain and returns what it cost. Any part
  /// beyond what is held is taken from [marketValue], the value of the whole
  /// amount.
  int removeAtCost(int amount, int marketValue) {
    final own = held <= 0 ? 0 : (amount < held ? amount : held);
    final ownCost = own == 0 ? 0 : proportion(cost, own, held);
    final missingCost = marketValue - proportion(marketValue, own, amount);
    held -= amount;
    cost -= ownCost + missingCost;
    return ownCost + missingCost;
  }
}
