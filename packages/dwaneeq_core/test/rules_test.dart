import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  group('Validation', () {
    final wallets = {
      for (final w in [
        wallet('cash'),
        wallet('card'),
        wallet('paypal', opening: const Money.zero(usd)),
        wallet('riyal', opening: const Money.zero(Currency.sar)),
      ])
        w.id: w,
    };
    final food = Category(id: 'food', name: 'A', type: CategoryType.expense);
    final salary = Category(id: 'pay', name: 'A', type: CategoryType.income);
    List<EntryProblem> problems(Entry entry) => validateEntry(
      entry,
      wallets: wallets,
      categories: {'food': food, 'pay': salary},
      baseCurrency: egp,
      today: day('2026-01-10'),
    );

    test('accepts normal entries, with or without a category', () {
      expect(problems(entry(EntryKind.expense, e('1'))), isEmpty);
      expect(
        problems(entry(EntryKind.refund, e('1'), category: 'food')),
        isEmpty,
      );
      expect(
        problems(
          entry(
            EntryKind.transfer,
            d('1'),
            wallet: 'paypal',
            to: 'cash',
            toAmount: e('50'),
          ),
        ),
        isEmpty,
      );
    });

    test('V1 bug: an expense cannot use an income category', () {
      expect(problems(entry(EntryKind.expense, e('1'), category: 'pay')), [
        EntryProblem.categoryTypeWrong,
      ]);
      expect(categoryAfterKindChange(salary, EntryKind.expense), isNull);
      expect(categoryAfterKindChange(food, EntryKind.refund), 'food');
      expect(categoryAfterKindChange(food, EntryKind.transfer), isNull);
    });

    test('V1 bug: foreign money without a rate is refused', () {
      expect(problems(entry(EntryKind.income, d('100'), wallet: 'paypal')), [
        EntryProblem.baseValueMissing,
      ]);
      expect(
        problems(
          entry(
            EntryKind.transfer,
            d('1'),
            wallet: 'paypal',
            to: 'riyal',
            toAmount: Money.parse('3.75', Currency.sar),
          ),
        ),
        [EntryProblem.baseValueMissing],
      );
    });

    test('finds every other broken rule', () {
      final cases = {
        EntryProblem.amountNotPositive: entry(EntryKind.expense, e('0')),
        EntryProblem.dateInFuture: entry(
          EntryKind.expense,
          e('1'),
          on: '2026-01-11',
        ),
        EntryProblem.walletMissing: entry(
          EntryKind.expense,
          e('1'),
          wallet: null,
        ),
        EntryProblem.walletUnknown: entry(
          EntryKind.expense,
          e('1'),
          wallet: 'x',
        ),
        EntryProblem.currencyDiffersFromWallet: entry(
          EntryKind.expense,
          e('1'),
          wallet: 'paypal',
        ),
        EntryProblem.destinationMissing: entry(EntryKind.transfer, e('1')),
        EntryProblem.destinationNotAllowed: entry(
          EntryKind.expense,
          e('1'),
          to: 'card',
        ),
        EntryProblem.sameWallet: entry(EntryKind.transfer, e('1'), to: 'cash'),
        EntryProblem.sameCurrencyDifferentAmounts: entry(
          EntryKind.transfer,
          e('10'),
          to: 'card',
          toAmount: e('9'),
        ),
        EntryProblem.categoryUnknown: entry(
          EntryKind.expense,
          e('1'),
          category: 'x',
        ),
        EntryProblem.personMissing: entry(EntryKind.given, e('1')),
        EntryProblem.baseValueWrong: entry(
          EntryKind.expense,
          e('1'),
          base: e('2'),
        ),
      };
      cases.forEach((problem, entry) => expect(problems(entry), [problem]));
    });
  });

  test('merged categories are followed, even in a circle', () {
    final tree = CategoryTree([
      Category(id: 'home', name: 'Home', type: CategoryType.expense),
      Category(
        id: 'bread',
        name: 'Bread',
        type: CategoryType.expense,
        parentId: 'home',
      ),
      Category(
        id: 'old',
        name: 'Old',
        type: CategoryType.expense,
        mergedIntoId: 'bread',
      ),
      Category(
        id: 'a',
        name: 'A',
        type: CategoryType.expense,
        mergedIntoId: 'b',
      ),
      Category(
        id: 'b',
        name: 'B',
        type: CategoryType.expense,
        mergedIntoId: 'a',
      ),
    ]);
    final entries = [
      entry(EntryKind.expense, e('30'), category: 'old'),
      entry(EntryKind.expense, e('10'), category: 'bread'),
      entry(EntryKind.expense, e('5')),
    ];
    expect(spendingByCategory(entries, tree, egp), {
      'bread': e('40'),
      null: e('5'),
    });
    expect(spendingByCategory(entries, tree, egp, topLevelOnly: true), {
      'home': e('40'),
      null: e('5'),
    });
    expect(tree.resolve('a'), isNotNull);
  });

  group('Schedules', () {
    Schedule bill({
      String id = 'bill',
      String start = '2026-01-31',
      String amount = '100',
      RepeatUnit unit = RepeatUnit.month,
      int every = 1,
      AmountMode mode = AmountMode.average,
      String? end,
    }) => Schedule(
      id: id,
      name: id,
      kind: EntryKind.expense,
      amount: e(amount),
      startOn: day(start),
      unit: unit,
      every: every,
      amountMode: mode,
      endOn: end == null ? null : day(end),
    );
    List<String> dates(Schedule s, String until) => [
      for (final date in s.dueDates(until: day(until))) '$date',
    ];

    test('day 31 uses the last day of short months and then returns', () {
      expect(dates(bill(), '2026-04-30'), [
        '2026-01-31',
        '2026-02-28',
        '2026-03-31',
        '2026-04-30',
      ]);
    });

    test('repeats every N days or weeks until its end', () {
      expect(
        dates(
          bill(
            start: '2026-01-01',
            unit: RepeatUnit.week,
            every: 2,
            end: '2026-01-29',
          ),
          '2026-12-31',
        ),
        ['2026-01-01', '2026-01-15', '2026-01-29'],
      );
      expect(
        dates(
          bill(start: '2026-01-01', unit: RepeatUnit.day, every: 10),
          '2026-01-21',
        ),
        ['2026-01-01', '2026-01-11', '2026-01-21'],
      );
    });

    test('expected amounts follow the real ones', () {
      final real = [e('10'), e('100'), e('200'), e('400')];
      expect(bill().expectedAmount([]), e('100'));
      expect(bill().expectedAmount(real), e('233.33'));
      expect(bill(mode: AmountMode.last).expectedAmount(real), e('400'));
      expect(bill(mode: AmountMode.fixed).expectedAmount(real), e('100'));
    });

    test('missed dates stay separate; handled ones disappear', () {
      ScheduleEvent event(String due, ScheduleEventStatus s, [String? to]) =>
          ScheduleEvent(
            id: 'event-$due',
            scheduleId: 'bill',
            dueOn: day(due),
            status: s,
            postponedTo: to == null ? null : day(to),
          );
      final pending = pendingItems(
        schedules: [bill(start: '2026-01-05')],
        events: [
          event('2026-01-05', ScheduleEventStatus.confirmed),
          event('2026-02-05', ScheduleEventStatus.skipped),
          event('2026-03-05', ScheduleEventStatus.postponed, '2026-05-20'),
        ],
        entries: [
          entry(EntryKind.expense, e('130'), scheduleEvent: 'event-2026-01-05'),
        ],
        until: day('2026-05-31'),
      );
      expect(
        [for (final p in pending) '${p.dueOn} ${p.payOn}'],
        [
          '2026-04-05 2026-04-05',
          '2026-05-05 2026-05-05',
          '2026-03-05 2026-05-20',
        ],
      );
      expect(pending.first.expected, e('130'));
    });

    test('free to spend: the example in section 9', () {
      FreeToSpend at(String today, List<Schedule> schedules) =>
          calculateFreeToSpend(
            walletBalances: {
              'cash': e('1000'),
              'card': e('4000'),
              'paypal': d('100'),
            },
            personBalances: {
              'owed': {egp: e('-300')},
              'owes': {egp: e('224')},
            },
            schedules: schedules,
            events: const [],
            entries: const [],
            baseCurrency: egp,
            today: day(today),
          );
      final bills = [
        bill(id: 'late', start: '2026-11-28', amount: '150', end: '2026-11-28'),
        bill(id: 'power', start: '2026-12-31', amount: '2000'),
        bill(id: 'book', start: '2027-01-03', amount: '1900'),
      ];
      final middle = at('2026-12-11', bills);
      expect(middle.inWallets, e('5000'));
      expect(middle.reallyYours, e('4700'));
      expect(middle.billsLeft, e('2150'));
      expect(middle.free, e('2550'));
      expect(middle.nextMonthReminder, isNull);

      expect(at('2026-12-24', bills).nextMonthReminder, isNull);
      final reminder = at('2026-12-25', bills).nextMonthReminder!;
      expect(reminder.total, e('3900'));
      expect(reminder.firstOn, day('2027-01-03'));
      expect(at('2026-12-25', bills).free, e('2550'));
    });
  });

  group('Insight', () {
    final today = day('2026-03-02');
    List<Entry> daily(int days, {String amount = '100'}) => [
      for (var ago = 1; ago <= days; ago++)
        entry(EntryKind.expense, e(amount), on: '${today.addDays(-ago)}'),
    ];
    EverydaySpending? everyday(List<Entry> entries) =>
        everydaySpending(entries: entries, baseCurrency: egp, today: today);

    test('stays hidden until there is enough history', () {
      expect(everyday([]), isNull);
      expect(everyday(daily(27)), isNull);
      expect(everyday(daily(28)), isNotNull);
      final fewActiveDays = [
        ...daily(10),
        entry(EntryKind.expense, e('1'), on: '2026-01-01'),
      ];
      expect(everyday(fewActiveDays), isNull);
    });

    test('leaves out bills, rare large amounts and their refunds', () {
      final large = entry(EntryKind.expense, e('10000'), on: '2026-02-20');
      final result = everyday([
        ...daily(56),
        large,
        entry(
          EntryKind.refund,
          e('9000'),
          on: '2026-02-21',
          refundOf: large.id,
        ),
        entry(
          EntryKind.expense,
          e('2000'),
          on: '2026-02-10',
          scheduleEvent: 'x',
        ),
        entry(EntryKind.refund, e('50'), on: '2026-02-11'),
      ])!;
      expect(result.days, 56);
      expect(result.total, e('5550'));
    });

    test('money lasts until daily spending and bills use it up', () {
      int? lasts(String money, [List<PendingItem> bills = const []]) =>
          daysMoneyLasts(
            money: e(money),
            everyday: EverydaySpending(e('5600'), 56),
            bills: bills,
            today: today,
          );
      PendingItem billOn(String date, String amount) {
        final schedule = Schedule(
          id: 's',
          name: 's',
          kind: EntryKind.expense,
          amount: e(amount),
          startOn: day(date),
          unit: RepeatUnit.month,
        );
        return PendingItem(schedule, day(date), day(date), e(amount));
      }

      expect(lasts('1000'), 10);
      expect(lasts('1000', [billOn('2026-03-07', '300')]), 7);
      expect(lasts('1000', [billOn('2026-02-01', '1001')]), 0);
      expect(lasts('-5'), 0);
      expect(lasts('36500'), isNull);
      expect(lasts('36499'), 364);
    });

    test('what is usual on a weekday and missing is found', () {
      final categories = CategoryTree([
        Category(id: 'bus', name: 'Bus', type: CategoryType.expense),
        Category(id: 'tea', name: 'Tea', type: CategoryType.expense),
      ]);
      Entry on(String date, String category) =>
          entry(EntryKind.expense, e('5'), on: date, category: category);
      List<String> missing(List<Entry> entries) => missingUsuals(
        entries: entries,
        categories: categories,
        day: day('2026-03-29'),
      );
      final usual = [
        on('2026-03-08', 'bus'),
        on('2026-03-15', 'bus'),
        on('2026-03-22', 'bus'),
        // Twice on one day is still one week.
        on('2026-03-15', 'tea'),
        on('2026-03-22', 'tea'),
        on('2026-03-22', 'tea'),
        // Another weekday, and too long ago.
        on('2026-03-21', 'tea'),
        on('2026-02-22', 'tea'),
      ];
      expect(missing(usual), ['bus']);
      expect(missing([...usual, on('2026-03-29', 'bus')]), isEmpty);
    });

    test('warns only when a category is far above its usual level', () {
      final tree = CategoryTree([
        Category(id: 'coffee', name: 'Coffee', type: CategoryType.expense),
        Category(id: 'rides', name: 'Rides', type: CategoryType.expense),
      ]);
      Entry spend(String on, String amount, String category) =>
          entry(EntryKind.expense, e(amount), on: on, category: category);
      List<HeadsUp> check(List<Entry> entries) => findHeadsUps(
        entries: entries,
        categories: tree,
        baseCurrency: egp,
        today: day('2026-05-15'),
      );
      final history = [
        for (final month in ['01', '02', '03', '04']) ...[
          spend('2026-$month-01', '60', 'coffee'),
          spend('2026-$month-02', '500', 'rides'),
          // After the 15th, so it must not count as usual by the 15th.
          spend('2026-$month-20', '900', 'coffee'),
        ],
      ];
      final warnings = check([
        ...history,
        spend('2026-05-10', '220', 'coffee'),
        spend('2026-05-10', '1000', 'rides'),
      ]);
      expect(warnings.single.categoryId, 'coffee');
      expect(warnings.single.usual, e('60'));
      expect(warnings.single.thisMonth, e('220'));
      expect(
        check([
          ...history.where((x) => x.occurredOn >= day('2026-03-01')),
          spend('2026-05-10', '9000', 'coffee'),
        ]),
        isEmpty,
      );
    });
  });
}
