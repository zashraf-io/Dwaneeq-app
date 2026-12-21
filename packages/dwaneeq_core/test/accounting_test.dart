import 'dart:math';

import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  Totals totals(List<Entry> entries, [List<ExchangeGain> gains = const []]) =>
      totalsFor(entries, gains, egp);

  group('Examples from section 3', () {
    final wallets = [wallet('cash'), wallet('card', opening: e('1000'))];

    test('withdrawing 200 with a fee of 5', () {
      final entries = [
        entry(EntryKind.transfer, e('200'), wallet: 'card', to: 'cash'),
        entry(EntryKind.expense, e('5'), wallet: 'card'),
      ];
      final balances = walletBalances(wallets, entries);
      expect(balances['card'], e('795'));
      expect(balances['cash'], e('200'));
      expect(totals(entries).spending, e('5'));
      expect(totals(entries).income, e('0'));
    });

    test('a shared purchase counts only the user\'s part', () {
      final entries = [
        entry(EntryKind.expense, e('100'), wallet: 'card'),
        entry(EntryKind.given, e('200'), wallet: 'card', person: 'friend'),
      ];
      expect(walletBalances(wallets, entries)['card'], e('700'));
      expect(personBalances(entries)['friend']![egp], e('200'));
      expect(totals(entries).spending, e('100'));
    });

    test('a friend pays for the user', () {
      final entries = [
        entry(EntryKind.received, e('50'), person: 'friend'),
        entry(EntryKind.expense, e('50')),
      ];
      expect(walletBalances(wallets, entries)['cash'], e('0'));
      expect(personBalances(entries)['friend']![egp], e('-50'));
      expect(totals(entries).spending, e('50'));
      expect(totals(entries).income, e('0'));
    });

    test('forgiving a debt turns it into spending', () {
      final entries = [
        entry(EntryKind.given, e('80'), wallet: 'card', person: 'friend'),
        entry(EntryKind.received, e('30'), person: 'friend'),
        entry(EntryKind.forgivenByMe, e('50'), person: 'friend'),
      ];
      expect(personBalances(entries)['friend']![egp], e('0'));
      expect(totals(entries).spending, e('50'));
      expect(totals(entries).income, e('0'));
    });

    test('a refund lowers spending and is never income', () {
      final tree = CategoryTree([
        Category(id: 'clothes', name: 'Clothes', type: CategoryType.expense),
      ]);
      final bought = entry(
        EntryKind.expense,
        e('300'),
        on: '2026-01-20',
        category: 'clothes',
      );
      final returned = entry(
        EntryKind.refund,
        e('300'),
        on: '2026-02-02',
        category: 'clothes',
        refundOf: bought.id,
      );
      final all = [bought, returned];
      expect(totals(all).spending, e('0'));
      expect(totals(all).income, e('0'));
      expect(spendingByCategory(all, tree, egp)['clothes'], e('0'));

      // January stays as it was. February shows the money coming back.
      Totals month(String from, String to) =>
          totalsFor(all, const [], egp, from: day(from), to: day(to));
      expect(month('2026-01-01', '2026-01-31').spending, e('300'));
      expect(month('2026-02-01', '2026-02-28').spending, e('-300'));
    });

    test('income is grouped by its top-level category', () {
      final tree = CategoryTree([
        Category(id: 'job', name: 'Job', type: CategoryType.income),
        Category(
          id: 'bonus',
          name: 'Bonus',
          type: CategoryType.income,
          parentId: 'job',
        ),
        Category(id: 'food', name: 'Food', type: CategoryType.expense),
      ]);
      final entries = [
        entry(EntryKind.income, e('800'), category: 'job'),
        entry(EntryKind.income, e('200'), category: 'bonus'),
        entry(EntryKind.income, e('5')),
        entry(EntryKind.expense, e('30'), category: 'food'),
      ];
      expect(incomeByCategory(entries, tree, egp, topLevelOnly: true), {
        'job': e('1000'),
        null: e('5'),
      });
      expect(incomeByCategory(entries, tree, egp), {
        'job': e('800'),
        'bonus': e('200'),
        null: e('5'),
      });
    });

    test('correcting a balance', () {
      expect(balanceCorrection(calculated: e('100'), real: e('100')), isNull);
      final down = balanceCorrection(calculated: e('100'), real: e('70'))!;
      expect(down.kind, EntryKind.adjustDown);
      expect(down.amount, e('30'));
      final up = balanceCorrection(calculated: e('100'), real: e('115'))!;
      expect(up.kind, EntryKind.adjustUp);

      final result = totals([
        entry(down.kind, down.amount),
        entry(up.kind, up.amount),
      ]);
      expect(result.spending, e('30'));
      expect(result.unrecorded, e('30'));
      expect(result.income, e('0'));
    });

    test('entries before the opening date change reports, not balances', () {
      final late = [
        wallet('cash', opening: e('500'), openingDate: '2026-03-01'),
      ];
      final entries = [entry(EntryKind.expense, e('20'), on: '2026-02-28')];
      expect(walletBalances(late, entries)['cash'], e('500'));
      expect(totals(entries).spending, e('20'));
    });

    test('imported history changes reports, not balances', () {
      final entries = [
        entry(
          EntryKind.income,
          d('100'),
          base: e('4800'),
          wallet: null,
          source: EntrySource.import,
        ),
        entry(
          EntryKind.given,
          e('40'),
          person: 'friend',
          wallet: null,
          source: EntrySource.import,
        ),
      ];
      expect(walletBalances(wallets, entries)['cash'], e('0'));
      expect(personBalances(entries), isEmpty);
      expect(
        calculateCurrencyCosts(
          wallets: wallets,
          entries: entries,
          baseCurrency: egp,
        ).positions,
        isEmpty,
      );
      expect(totals(entries).income, e('4800'));
    });
  });

  group('Foreign money', () {
    final wallets = [
      wallet('cash'),
      wallet('paypal', opening: const Money.zero(usd)),
      wallet('riyal', opening: const Money.zero(Currency.sar)),
    ];
    CurrencyCosts costs(List<Entry> entries, [List<Wallet>? own]) =>
        calculateCurrencyCosts(
          wallets: own ?? wallets,
          entries: entries,
          baseCurrency: egp,
        );
    Entry earn(String amount, String rate) =>
        entry(EntryKind.income, d(amount), wallet: 'paypal', rate: rate);
    Entry convert(String amount, String received) => entry(
      EntryKind.transfer,
      d(amount),
      wallet: 'paypal',
      to: 'cash',
      toAmount: e(received),
    );

    test('the worked example in section 4', () {
      final entries = [
        earn('100', '50'),
        earn('100', '54'),
        convert('100', '5300'),
      ];
      final result = costs(entries);
      expect(result.positions[usd]!.held, d('100'));
      expect(result.positions[usd]!.cost, e('5200'));
      expect(result.gains.single.amount, e('100'));

      final report = totals(entries, result.gains);
      expect(report.income, e('10400'));
      expect(report.exchangeGain, e('100'));
      expect(report.spending, e('0'));
    });

    test('V1 bug: a later rate never changes recorded income', () {
      final before = earn('10', '50');
      expect(totals([before]).income, e('500'));
      expect(totals([before, earn('10', '100')]).income, e('1500'));
    });

    test('converting at a worse rate is a loss', () {
      final result = costs([earn('100', '50'), convert('100', '4900')]);
      expect(result.gains.single.amount, e('-100'));
      expect(result.positions[usd]!.held, d('0'));
      expect(result.positions[usd]!.cost, e('0'));
    });

    test('buying dollars, then spending them at a higher rate', () {
      final entries = [
        entry(EntryKind.transfer, e('5000'), to: 'paypal', toAmount: d('100')),
        entry(EntryKind.expense, d('10'), wallet: 'paypal', rate: '55'),
      ];
      final result = costs(entries);
      expect(totals(entries).spending, e('550'));
      expect(result.gains.single.amount, e('50'));
      expect(result.positions[usd]!.cost, e('4500'));
    });

    test('changing dollars to riyals moves the cost without a gain', () {
      final result = costs([
        earn('100', '50'),
        entry(
          EntryKind.transfer,
          d('40'),
          wallet: 'paypal',
          to: 'riyal',
          toAmount: Money.parse('150', Currency.sar),
          base: e('2200'),
        ),
      ]);
      expect(result.gains, isEmpty);
      expect(result.positions[usd]!.cost, e('3000'));
      expect(result.positions[Currency.sar]!.cost, e('2000'));
    });

    test('changing more than is held to riyals has no false gain', () {
      final result = costs([
        earn('10', '50'),
        entry(EntryKind.received, d('10'), wallet: 'paypal', person: 'friend'),
        entry(
          EntryKind.transfer,
          d('20'),
          wallet: 'paypal',
          to: 'riyal',
          toAmount: Money.parse('75', Currency.sar),
          base: e('1200'),
        ),
      ]);
      expect(result.gains, isEmpty);
      expect(result.positions[Currency.sar]!.cost, e('1100'));
      expect(result.positions[usd]!.held, d('-10'));
      expect(result.positions[usd]!.cost, e('-600'));
    });

    test('borrowed dollars: the loss appears when they are earned back', () {
      final borrowed = [
        entry(EntryKind.received, d('100'), wallet: 'paypal', person: 'friend'),
        convert('100', '5000'),
      ];
      expect(costs(borrowed).gains, isEmpty);

      final repaid = [
        ...borrowed,
        earn('100', '55'),
        entry(EntryKind.given, d('100'), wallet: 'paypal', person: 'friend'),
      ];
      final result = costs(repaid);
      expect(result.gains.single.amount, e('-500'));
      expect(result.positions[usd]!.held, d('0'));
      expect(walletBalances(wallets, repaid)['paypal'], d('0'));
      expect(personBalances(repaid)['friend']![usd], d('0'));
    });

    test('an opening balance uses its own rate', () {
      final own = [
        wallet('cash'),
        wallet('paypal', opening: d('50'), openingRate: '48'),
      ];
      expect(costs([convert('50', '2500')], own).gains.single.amount, e('100'));
      expect(
        () => costs([], [wallet('paypal', opening: d('50'))]),
        throwsStateError,
      );
    });
  });

  test('random histories always add up', () {
    const kinds = EntryKind.values;
    final currencies = [egp, egp, usd, usd, Currency.sar];
    for (var seed = 0; seed < 2000; seed++) {
      final random = Random(seed);
      Money amount(Currency c) => Money(1 + random.nextInt(50000), c);
      Rate rate() =>
          Rate.parse('${1 + random.nextInt(60)}.${random.nextInt(9999)}');

      final wallets = [
        for (final (i, currency) in currencies.indexed)
          Wallet(
            id: 'w$i',
            name: 'w$i',
            type: WalletType.card,
            opening: Money(random.nextInt(3) * 10000, currency),
            openingDate: day('2026-01-01'),
            openingRate: rate(),
          ),
      ];
      final entries = <Entry>[];
      for (var i = 0; i < 40; i++) {
        final kind = kinds[random.nextInt(kinds.length)];
        final from = random.nextInt(wallets.length);
        final currency = wallets[from].currency;
        final value = amount(currency);
        final on = day('2026-01-01').addDays(random.nextInt(90)).toString();
        String? to;
        Money? toAmount;
        if (kind == EntryKind.transfer) {
          final other = (from + 1 + random.nextInt(4)) % wallets.length;
          to = wallets[other].id;
          toAmount = wallets[other].currency == currency
              ? value
              : amount(wallets[other].currency);
        }
        entries.add(
          entry(
            kind,
            value,
            on: on,
            wallet: wallets[from].id,
            to: to,
            toAmount: toAmount,
            person: 'p${random.nextInt(3)}',
            base: currency == egp ? value : rate().convert(value, egp),
          ),
        );
      }
      for (final item in entries) {
        expect(
          validateEntry(
            item,
            wallets: {for (final w in wallets) w.id: w},
            categories: const {},
            baseCurrency: egp,
            today: day('2026-12-31'),
          ),
          isEmpty,
          reason: 'seed $seed',
        );
      }

      final balances = walletBalances(wallets, entries);
      final people = personBalances(entries);
      final costs = calculateCurrencyCosts(
        wallets: wallets,
        entries: entries,
        baseCurrency: egp,
      );
      int walletsAndPeople(Currency currency) =>
          balances.values
              .where((m) => m.currency == currency)
              .fold(0, (sum, m) => sum + m.minor) +
          people.values.fold(0, (sum, p) => sum + (p[currency]?.minor ?? 0));

      var worth = walletsAndPeople(egp);
      costs.positions.forEach((currency, position) {
        // The position is exactly what is in wallets and owed by people.
        expect(
          position.held.minor,
          walletsAndPeople(currency),
          reason: 'seed $seed $currency',
        );
        expect(
          position.cost.minor * position.held.minor >= 0 &&
              (position.held.minor != 0 || position.cost.minor == 0),
          isTrue,
          reason: 'seed $seed: $currency cost has the wrong sign',
        );
        worth += position.cost.minor;
      });

      // Everything owned came from somewhere: openings, income, corrections
      // and exchange gains, less spending. Transfers and debts add nothing.
      final report = totalsFor(entries, costs.gains, egp);
      final openings = wallets.fold(
        0,
        (sum, w) =>
            sum +
            (w.currency == egp
                ? w.opening.minor
                : w.openingRate!.convert(w.opening, egp).minor),
      );
      final corrections = entries
          .where((x) => x.kind == EntryKind.adjustUp)
          .fold(0, (sum, x) => sum + x.base!.minor);
      expect(
        worth,
        openings +
            corrections +
            report.income.minor -
            report.spending.minor +
            report.exchangeGain.minor,
        reason: 'seed $seed',
      );

      // The order in which rows are read must not matter.
      final shuffled = calculateCurrencyCosts(
        wallets: wallets.reversed,
        entries: [...entries]..shuffle(random),
        baseCurrency: egp,
      );
      for (final currency in costs.positions.keys) {
        expect(
          shuffled.positions[currency]!.cost,
          costs.positions[currency]!.cost,
          reason: 'seed $seed',
        );
      }
    }
  });
}
