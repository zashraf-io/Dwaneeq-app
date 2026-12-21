import 'dart:convert';

import 'package:drift/native.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  late LocalDatabase database;
  late Actions actions;
  late String cash;
  late DateTime now;

  setUp(() async {
    now = DateTime(2026, 3, 15, 20);
    database = LocalDatabase(NativeDatabase.memory());
    actions = Actions(database, now: () => now);
    cash = await startWithCash(actions);
  });
  tearDown(() => database.close());

  Future<List<Entry>> entries() => actions.read.entries().get();

  Future<Money> balance(String walletId) async => walletBalances(
    await actions.read.wallets.get(),
    await entries(),
  )[walletId]!;

  Future<String> dollars({String opening = '0', String? rate}) =>
      actions.wallets.add(
        WalletInput(
          name: 'Dollars',
          type: WalletType.online,
          opening: d(opening),
          openingDate: day('2026-01-01'),
          openingRate: rate == null ? null : Rate.parse(rate),
        ),
      );

  EntryInput expense(
    String amount, {
    String? id,
    String on = '2026-03-10',
    String? wallet,
    String? category,
    String note = '',
  }) => EntryInput(
    id: id,
    kind: EntryKind.expense,
    occurredOn: day(on),
    amount: e(amount),
    walletId: wallet ?? cash,
    categoryId: category,
    note: note,
  );

  EntryInput foreign(
    EntryKind kind,
    String amount,
    String wallet, {
    String? id,
    String on = '2026-03-10',
    String? rate,
    String? refundOf,
    String note = '',
  }) => EntryInput(
    id: id,
    kind: kind,
    occurredOn: day(on),
    amount: d(amount),
    walletId: wallet,
    rate: rate == null ? null : Rate.parse(rate),
    refundOfId: refundOf,
    note: note,
  );

  /// The row changes of every outbox item, oldest first.
  Future<List<List<Map<String, dynamic>>>> outbox() async => [
    for (final row in await database.select(database.outbox).get())
      (jsonDecode(row.payload) as List<dynamic>).cast<Map<String, dynamic>>(),
  ];

  /// Runs [work] and returns only what it added to the outbox.
  Future<List<List<Map<String, dynamic>>>> sentBy(
    Future<void> Function() work,
  ) async {
    final before = (await outbox()).length;
    await work();
    return (await outbox()).sublist(before);
  }

  Matcher refuses(ActionProblem problem) => throwsA(
    isA<ActionRefused>().having((error) => error.problem, 'problem', problem),
  );

  Matcher refusesEntry(EntryProblem problem) => throwsA(
    isA<EntriesRefused>().having(
      (error) => error.problems.expand((list) => list),
      'problems',
      contains(problem),
    ),
  );

  group('saving', () {
    test('an entry comes back exactly as it was saved', () async {
      final food = await actions.categories.add('Food', CategoryType.expense);
      final mona = await actions.people.add('Mona');
      final saved = await actions.entries.add([
        EntryInput(
          kind: EntryKind.expense,
          occurredOn: day('2026-03-10'),
          amount: e('12.50'),
          walletId: cash,
          categoryId: food,
          personId: mona,
          note: ' عيش ',
          rawText: '12.5 عيش',
        ),
      ]);
      final read = (await entries()).single;
      expect(read.id, saved.single.id);
      expect(read.createdAt, now.toUtc());
      expect(read.amount, e('12.50'));
      expect(read.base, e('12.50'));
      expect(read.categoryId, food);
      expect(read.personId, mona);
      expect(read.note, 'عيش');
      expect(read.rawText, '12.5 عيش');
      expect(read.groupId, isNull);
      expect(await balance(cash), e('987.50'));
    });

    test('a group is one change, and keeps its order', () async {
      final card = await actions.wallets.add(
        WalletInput(
          name: 'Card',
          type: WalletType.card,
          opening: e('500'),
          openingDate: day('2026-01-01'),
        ),
      );
      final sent = await sentBy(
        () => actions.entries.add([
          EntryInput(
            kind: EntryKind.transfer,
            occurredOn: day('2026-03-10'),
            amount: e('200'),
            walletId: card,
            toWalletId: cash,
            toAmount: e('200'),
          ),
          expense('5', wallet: card),
        ]),
      );
      expect(sent.single.map((row) => row['action']), ['insert', 'insert']);
      final saved = await entries();
      expect(saved.map((entry) => entry.kind), [
        EntryKind.transfer,
        EntryKind.expense,
      ]);
      expect(saved.first.groupId, isNotNull);
      expect(saved.first.groupId, saved.last.groupId);
      expect(await balance(card), e('295'));
      expect(await balance(cash), e('1200'));
    });

    test('one wrong row stops the whole group', () async {
      final sent = await sentBy(
        () => expectLater(
          actions.entries.add([expense('5'), expense('0')]),
          refusesEntry(EntryProblem.amountNotPositive),
        ),
      );
      expect(sent, isEmpty);
      expect(await entries(), isEmpty);
    });

    test(
      'a category made while logging goes away with a refused entry',
      () async {
        await expectLater(
          actions.together(() async {
            final id = await actions.categories.add(
              'New',
              CategoryType.expense,
            );
            await actions.entries.add([expense('0', category: id)]);
          }),
          throwsA(isA<EntriesRefused>()),
        );
        expect(await actions.read.categories.get(), isEmpty);

        final sent = await sentBy(
          () => actions.together(() async {
            final id = await actions.categories.add(
              'New',
              CategoryType.expense,
            );
            await actions.entries.add([expense('3', category: id)]);
          }),
        );
        expect(sent.single.map((row) => row['table']), [
          'categories',
          'entries',
        ]);
      },
    );

    test('a refused action inside a change sends nothing of its own', () async {
      final sent = await sentBy(
        () => actions.together(() async {
          await actions.people.add('Mona');
          await expectLater(
            actions.together(() async {
              await actions.people.add('Omar');
              await actions.people.add('mona');
            }),
            refuses(ActionProblem.nameTaken),
          );
        }),
      );
      expect(sent.single.map((row) => row['values']['name']), ['Mona']);
      expect((await actions.read.people.get()).map((p) => p.name), ['Mona']);
    });

    test('unknown people, purchases and future dates are refused', () async {
      EntryInput given(String? person, {String on = '2026-03-10'}) =>
          EntryInput(
            kind: EntryKind.given,
            occurredOn: day(on),
            amount: e('5'),
            walletId: cash,
            personId: person,
          );
      await expectLater(
        actions.entries.add([given('nobody')]),
        refusesEntry(EntryProblem.personUnknown),
      );
      final mona = await actions.people.add('Mona');
      await expectLater(
        actions.entries.add([given(mona, on: '2026-03-16')]),
        refusesEntry(EntryProblem.dateInFuture),
      );
      await expectLater(
        actions.entries.add([
          EntryInput(
            kind: EntryKind.refund,
            occurredOn: day('2026-03-10'),
            amount: e('5'),
            walletId: cash,
            refundOfId: 'nothing',
          ),
        ]),
        refusesEntry(EntryProblem.refundOfUnknown),
      );
    });

    test('history works with one date, both and neither', () async {
      for (final on in ['2026-03-01', '2026-03-05', '2026-03-09']) {
        await actions.entries.add([expense('1', on: on)]);
      }
      Future<int> count({String? from, String? to}) async =>
          (await actions.read
                  .entries(
                    from: from == null ? null : day(from),
                    to: to == null ? null : day(to),
                  )
                  .get())
              .length;
      expect(await count(), 3);
      expect(await count(from: '2026-03-05'), 2);
      expect(await count(to: '2026-03-01'), 1);
      expect(await count(from: '2026-03-02', to: '2026-03-05'), 1);
    });

    test('screens are told when entries change', () async {
      final counts = actions.read
          .entries()
          .watch()
          .map((entries) => entries.length)
          .distinct();
      final expected = expectLater(counts, emitsInOrder([0, 1, 0]));
      await pumpEventQueue();
      final saved = await actions.entries.add([expense('5')]);
      await pumpEventQueue();
      await actions.entries.delete(saved.single.id);
      await expected;
    });
  });

  group('forgiving', () {
    EntryInput debt(
      EntryKind kind,
      String amount,
      String person, {
      String? id,
    }) => EntryInput(
      id: id,
      kind: kind,
      occurredOn: day('2026-03-10'),
      amount: e(amount),
      walletId: kind.isForgiveness ? null : cash,
      personId: person,
    );
    final refusesTooMuch = refusesEntry(EntryProblem.forgivesTooMuch);

    test('only history can be without a wallet', () async {
      final input = EntryInput(
        kind: EntryKind.expense,
        occurredOn: day('2026-01-05'),
        amount: e('20'),
      );
      await expectLater(
        actions.entries.add([input]),
        throwsA(isA<EntriesRefused>()),
      );
      final saved = await actions.entries.addAll([
        [input],
      ], isHistory: true);

      expect(saved.single.single.source, EntrySource.import);
      expect(saved.single.single.isReportOnly, isTrue);
    });

    test('a draft is kept on the device until it is emptied', () async {
      expect(await actions.drafts.read('notes'), '');
      await actions.drafts.write('notes', '20 coffee');
      await actions.drafts.write('notes', '20 coffee\n5 bread');
      expect(await actions.drafts.read('notes'), '20 coffee\n5 bread');
      await actions.drafts.write('notes', '');
      expect(await actions.drafts.read('notes'), '');
    });

    test('only what is owed can be forgiven', () async {
      final omar = await actions.people.add('Omar');
      Future<void> add(EntryKind kind, String amount) =>
          actions.entries.add([debt(kind, amount, omar)]);
      await expectLater(add(EntryKind.forgivenByMe, '10'), refusesTooMuch);
      await expectLater(add(EntryKind.forgivenToMe, '10'), refusesTooMuch);
      await add(EntryKind.given, '224');
      await add(EntryKind.received, '10');
      await expectLater(add(EntryKind.forgivenByMe, '215'), refusesTooMuch);
      await expectLater(add(EntryKind.forgivenToMe, '1'), refusesTooMuch);
      await add(EntryKind.forgivenByMe, '214');
      expect(personBalances(await entries())[omar]![egp], e('0'));

      await add(EntryKind.received, '30');
      await expectLater(add(EntryKind.forgivenByMe, '1'), refusesTooMuch);
      await add(EntryKind.forgivenToMe, '30');
      expect(personBalances(await entries())[omar]![egp], e('0'));
    });

    test('changing it does not count it twice', () async {
      final omar = await actions.people.add('Omar');
      await actions.entries.add([debt(EntryKind.given, '100', omar)]);
      final id = (await actions.entries.add([
        debt(EntryKind.forgivenByMe, '60', omar),
      ])).single.id;
      await actions.entries.edit(id, [
        debt(EntryKind.forgivenByMe, '100', omar, id: id),
      ]);
      await expectLater(
        actions.entries.edit(id, [
          debt(EntryKind.forgivenByMe, '101', omar, id: id),
        ]),
        refusesTooMuch,
      );
    });
  });

  group('editing and deleting', () {
    test('only the changed columns are sent', () async {
      final saved = await actions.entries.add([expense('5', note: 'tea')]);
      final id = saved.single.id;
      final sent = await sentBy(
        () => actions.entries.edit(id, [expense('5', id: id, note: 'coffee')]),
      );
      expect(sent.single.single, {
        'table': 'entries',
        'id': id,
        'action': 'update',
        'values': {'note': 'coffee'},
      });
      final same = await sentBy(
        () => actions.entries.edit(id, [expense('5', id: id, note: 'coffee')]),
      );
      expect(same, isEmpty);
    });

    test('a group can gain and lose rows, and undo keeps the result', () async {
      final single = (await actions.entries.add([expense('100')])).single.id;
      final grown = await actions.entries.edit(single, [
        expense('100', id: single),
        expense('5'),
      ]);
      expect(grown.first.groupId, isNotNull);
      expect(grown.first.groupId, grown.last.groupId);

      now = now.add(const Duration(minutes: 1));
      await actions.entries.edit(single, [expense('90', id: single)]);
      expect((await entries()).map((entry) => entry.amount), [e('90')]);

      now = now.add(const Duration(minutes: 1));
      await actions.entries.delete(single);
      expect(await entries(), isEmpty);
      await actions.entries.restore(single);
      expect((await entries()).map((entry) => entry.amount), [e('90')]);
    });

    test(
      'deleting one row deletes its group, and undo brings it back',
      () async {
        final saved = await actions.entries.add([expense('1'), expense('2')]);
        final deleted = await sentBy(
          () => actions.entries.delete(saved.last.id),
        );
        expect(deleted.single.map((row) => row['action']), [
          'delete',
          'delete',
        ]);
        expect(await balance(cash), e('1000'));
        final undone = await sentBy(
          () => actions.entries.restore(saved.first.id),
        );
        expect(undone.single.map((row) => row['action']), [
          'restore',
          'restore',
        ]);
        expect(await balance(cash), e('997'));
      },
    );

    test('a row of another group cannot be taken over', () async {
      final one = (await actions.entries.add([expense('1')])).single.id;
      final two = (await actions.entries.add([expense('2')])).single.id;
      await expectLater(
        actions.entries.edit(one, [expense('9', id: two)]),
        refuses(ActionProblem.notFound),
      );
    });

    test('correcting a balance records the difference', () async {
      final down = await actions.entries.correctBalance(cash, e('950'));
      expect(down!.kind, EntryKind.adjustDown);
      expect(await balance(cash), e('950'));
      expect(await actions.entries.correctBalance(cash, e('950')), isNull);
      await actions.entries.correctBalance(cash, e('960'));
      expect(await balance(cash), e('960'));
    });
  });

  group('foreign money', () {
    MarketRate market(String on, String perUsd) =>
        MarketRate(day(on), Currency.egp, Rate.parse(perUsd));

    test('without any rate the user is asked', () async {
      final wallet = await dollars();
      await expectLater(
        actions.entries.add([foreign(EntryKind.income, '100', wallet)]),
        refusesEntry(EntryProblem.baseValueMissing),
      );
    });

    test('a typed rate wins over the market and never changes', () async {
      final wallet = await dollars();
      await actions.rates.save([market('2026-03-10', '50')]);
      await actions.entries.add([
        foreign(EntryKind.income, '100', wallet, rate: '48.5'),
      ]);
      await actions.rates.save([market('2026-03-10', '60')]);
      final saved = (await entries()).single;
      expect(saved.base, e('4850'));
      expect(saved.rateSource, RateSource.user);
    });

    test('the rate of the day is fixed when later rates arrive', () async {
      final wallet = await dollars();
      await actions.rates.save([market('2026-03-10', '50')]);
      final id = (await actions.entries.add([
        foreign(EntryKind.income, '100', wallet),
      ])).single.id;
      await actions.rates.save([
        market('2026-03-10', '51'),
        market('2026-03-11', '60'),
      ]);
      expect((await entries()).single.base, e('5000'));
      await actions.entries.edit(id, [
        foreign(EntryKind.income, '100', wallet, id: id, note: 'design work'),
      ]);
      expect((await entries()).single.base, e('5000'));
      await actions.entries.edit(id, [
        foreign(EntryKind.income, '100', wallet, id: id, on: '2026-03-11'),
      ]);
      expect((await entries()).single.base, e('6000'));
    });

    test('a recent rate is an estimate until the real one arrives', () async {
      final wallet = await dollars();
      await actions.rates.save([market('2026-03-07', '50')]);
      await actions.entries.add([foreign(EntryKind.income, '100', wallet)]);
      expect((await entries()).single.rateSource, RateSource.estimate);
      expect((await entries()).single.base, e('5000'));

      await actions.rates.save([market('2026-03-09', '70')]);
      expect((await entries()).single.base, e('5000'));
      await actions.rates.save([market('2026-03-10', '52')]);
      expect((await entries()).single.base, e('5200'));
      expect((await entries()).single.rateSource, RateSource.market);
      await actions.rates.save([market('2026-03-10', '53')]);
      expect((await entries()).single.base, e('5200'));
    });

    test(
      'without a rate near the day, the nearest saved one is used',
      () async {
        final wallet = await dollars();
        await actions.rates.save([
          market('2026-01-05', '45'),
          market('2026-03-12', '60'),
        ]);
        await actions.entries.add([
          foreign(EntryKind.income, '1', wallet, on: '2026-03-01'),
          foreign(EntryKind.income, '1', wallet, on: '2026-01-02'),
        ]);
        expect(
          (await entries()).map((entry) => (entry.base, entry.rateSource)),
          [(e('45'), RateSource.estimate), (e('45'), RateSource.estimate)],
        );
        expect(await actions.rates.missingDays(), [
          day('2026-01-02'),
          day('2026-03-01'),
        ]);
        await actions.rates.save([
          market('2026-01-02', '44'),
          market('2026-03-01', '58'),
        ]);
        expect((await entries()).map((entry) => entry.base), [
          e('44'),
          e('58'),
        ]);
        expect(await actions.rates.missingDays(), isEmpty);
      },
    );

    test(
      'a day on which one of two currencies is missing is skipped',
      () async {
        await actions.rates.save([
          MarketRate(day('2026-03-08'), Currency.eur, Rate.parse('0.8')),
          market('2026-03-08', '40'),
          market('2026-03-09', '50'),
        ]);
        final found = await actions.rates.suggest(
          Currency.eur,
          day('2026-03-10'),
        );
        expect(found!.date, day('2026-03-08'));
        expect(found.rate, Rate.parse('50'));
        final latest = (await actions.read.latestRates.get())!;
        expect(latest.date, day('2026-03-09'));
        expect(latest.perUsd, {Currency.egp: Rate.parse('50')});
      },
    );

    test('a linked refund has the rate of its purchase', () async {
      final wallet = await dollars(opening: '100', rate: '40');
      await actions.rates.save([
        market('2026-03-07', '50'),
        market('2026-03-12', '60'),
      ]);
      final purchase = (await actions.entries.add([
        foreign(EntryKind.expense, '20', wallet, on: '2026-03-08'),
      ])).single.id;
      await actions.entries.add([
        foreign(
          EntryKind.refund,
          '20',
          wallet,
          on: '2026-03-12',
          refundOf: purchase,
        ),
      ]);
      expect((await entries()).last.base, e('1000'));
      await actions.rates.save([market('2026-03-08', '51')]);
      expect((await entries()).map((entry) => entry.base), [
        e('1020'),
        e('1020'),
      ]);
    });

    test('a correction is valued at the average cost', () async {
      final wallet = await dollars(opening: '100', rate: '40');
      await actions.entries.add([
        foreign(EntryKind.income, '100', wallet, rate: '50'),
      ]);
      final correction = await actions.entries.correctBalance(wallet, d('190'));
      expect(correction!.base, e('450'));
    });

    test('a conversion stores both amounts and needs no rate', () async {
      final wallet = await dollars(opening: '100', rate: '40');
      await actions.entries.add([
        EntryInput(
          kind: EntryKind.transfer,
          occurredOn: day('2026-03-10'),
          amount: d('100'),
          walletId: wallet,
          toWalletId: cash,
          toAmount: e('5000'),
        ),
      ]);
      expect((await entries()).single.toAmount, e('5000'));
      final costs = calculateCurrencyCosts(
        wallets: await actions.read.wallets.get(),
        entries: await entries(),
        baseCurrency: egp,
      );
      expect(costs.gains.single.amount, e('1000'));
    });

    test('rates between two other currencies go through the dollar', () async {
      await actions.rates.save([
        market('2026-03-10', '50'),
        MarketRate(day('2026-03-10'), Currency.eur, Rate.parse('0.8')),
      ]);
      final found = await actions.rates.suggest(
        Currency.eur,
        day('2026-03-10'),
      );
      expect(found!.rate, Rate.parse('62.5'));
    });
  });

  group('categories', () {
    Future<String> add(
      String name, {
      String? under,
      CategoryType type = CategoryType.expense,
    }) => actions.categories.add(name, type, parentId: under);

    test('a name is free under another parent or type only', () async {
      final food = await add('Food');
      await expectLater(add(' food '), refuses(ActionProblem.nameTaken));
      await expectLater(add('  '), refuses(ActionProblem.nameEmpty));
      await add('Food', under: food);
      await add('Food', type: CategoryType.income);
    });

    test('there are only two levels, of one type', () async {
      final food = await add('Food');
      final snacks = await add('Snacks', under: food);
      final work = await add('Work', type: CategoryType.income);
      final other = await add('Other');
      for (final parent in [snacks, work]) {
        await expectLater(
          add('New', under: parent),
          refuses(ActionProblem.parentNotAllowed),
        );
      }
      await expectLater(
        actions.categories.edit(food, name: 'Food', parentId: other),
        refuses(ActionProblem.parentNotAllowed),
      );
      await actions.categories.edit(snacks, name: 'Sweets', parentId: other);
    });

    test('a used category cannot be deleted', () async {
      final food = await add('Food');
      final saved = await actions.entries.add([expense('5', category: food)]);
      await actions.entries.delete(saved.single.id);
      await expectLater(
        actions.categories.delete(food),
        refuses(ActionProblem.inUse),
      );
      await actions.categories.archive(food);
      expect((await actions.read.categories.get()).single.isArchived, isTrue);

      final unused = await add('Unused');
      final child = await add('Child', under: unused);
      await expectLater(
        actions.categories.delete(unused),
        refuses(ActionProblem.inUse),
      );
      await actions.categories.delete(child);
      await actions.categories.delete(unused);
      expect(await actions.read.categories.get(), hasLength(1));
    });

    test('merging moves entries and subcategories, and joins twins', () async {
      final from = await add('Eating');
      final fromTea = await add('Tea', under: from);
      final fromBread = await add('Bread', under: from);
      final into = await add('Food');
      final intoTea = await add('tea', under: into);
      await actions.entries.add([expense('1', category: from)]);
      await actions.entries.add([expense('2', category: fromTea)]);
      await actions.entries.add([expense('3', category: fromBread)]);
      final undone = (await actions.entries.add([
        expense('4', category: from),
      ])).single.id;
      await actions.entries.delete(undone);

      final sent = await sentBy(() => actions.categories.merge(from, into));
      expect(sent, hasLength(1));
      expect(
        {for (final entry in await entries()) entry.amount: entry.categoryId},
        {e('1'): into, e('2'): intoTea, e('3'): fromBread},
      );

      // Entries that still have the old category are found in the new one.
      await actions.entries.restore(undone);
      final tree = CategoryTree(await actions.read.categories.get());
      expect(
        spendingByCategory(await entries(), tree, egp, topLevelOnly: true),
        {into: e('10')},
      );
      final late = await actions.entries.add([expense('5', category: from)]);
      expect(late.single.categoryId, into);
      await expectLater(
        actions.categories.unarchive(from),
        refuses(ActionProblem.notFound),
      );
    });

    test('a merge that breaks the two levels or the type is refused', () async {
      final food = await add('Food');
      final tea = await add('Tea', under: food);
      final home = await add('Home');
      final rent = await add('Rent', under: home);
      final work = await add('Work', type: CategoryType.income);
      for (final into in [food, tea, rent, work]) {
        await expectLater(
          actions.categories.merge(food, into),
          refuses(ActionProblem.mergeNotAllowed),
        );
      }
    });
  });

  group('wallets', () {
    test('there is always one default', () async {
      final wallet = await dollars();
      await expectLater(
        actions.wallets.archive(cash),
        refuses(ActionProblem.isDefaultWallet),
      );
      await actions.wallets.makeDefault(wallet);
      await actions.wallets.archive(cash);
      await expectLater(
        actions.wallets.makeDefault(cash),
        refuses(ActionProblem.isArchived),
      );
      final defaults = (await actions.read.wallets.get()).where(
        (wallet) => wallet.isDefault,
      );
      expect(defaults.single.id, wallet);
    });

    test('two defaults after a sync become one, the latest', () async {
      final wallet = await dollars();
      for (final (id, time) in [(cash, '10:00'), (wallet, '11:00')]) {
        await database.customStatement(
          'UPDATE wallets SET is_default = 1, updated_at = ? WHERE id = ?',
          ['2026-03-10T$time:00.000000Z', id],
        );
      }
      final defaults = (await actions.read.wallets.get()).where(
        (wallet) => wallet.isDefault,
      );
      expect(defaults.single.id, wallet);
    });

    test('a used wallet keeps its currency and cannot be deleted', () async {
      final wallet = await dollars();
      WalletInput inEuros() => WalletInput(
        name: 'Dollars',
        type: WalletType.online,
        opening: const Money.zero(Currency.eur),
        openingDate: day('2026-01-01'),
      );
      await actions.wallets.edit(wallet, inEuros());
      await actions.wallets.edit(
        wallet,
        WalletInput(
          name: 'Dollars',
          type: WalletType.online,
          opening: const Money.zero(usd),
          openingDate: day('2026-01-01'),
        ),
      );
      await actions.entries.add([
        foreign(EntryKind.income, '5', wallet, rate: '50'),
      ]);
      await expectLater(
        actions.wallets.edit(wallet, inEuros()),
        refuses(ActionProblem.walletCurrencyFixed),
      );
      await expectLater(
        actions.wallets.delete(wallet),
        refuses(ActionProblem.inUse),
      );
    });

    test('foreign money at the start needs a rate', () async {
      await expectLater(
        dollars(opening: '10'),
        refuses(ActionProblem.openingRateMissing),
      );
    });

    test('the base currency is fixed after the first entry', () async {
      await expectLater(
        actions.profile.changeBaseCurrency(usd),
        refuses(ActionProblem.openingRateMissing),
      );
      await actions.entries.add([expense('5')]);
      await expectLater(
        actions.profile.changeBaseCurrency(usd),
        refuses(ActionProblem.baseCurrencyFixed),
      );
    });
  });

  group('schedules', () {
    ScheduleInput bill({
      String start = '2026-01-31',
      bool autoSave = false,
      AmountMode mode = AmountMode.fixed,
    }) => ScheduleInput(
      name: 'Internet',
      kind: EntryKind.expense,
      amount: e('100'),
      startOn: day(start),
      unit: RepeatUnit.month,
      walletId: cash,
      amountMode: mode,
      autoSave: autoSave,
    );

    Future<List<String>> waiting() async => [
      for (final item in pendingItems(
        schedules: await actions.read.schedules.get(),
        events: await actions.read.scheduleEvents.get(),
        entries: await entries(),
        until: day('2026-03-15'),
      ))
        '${item.payOn}',
    ];

    test('a confirmed date gives the same entry on every device', () async {
      final id = await actions.schedules.add(bill());
      expect(await waiting(), ['2026-01-31', '2026-02-28']);
      final first = await actions.schedules.confirm(
        id,
        day('2026-02-28'),
        expense('110'),
      );
      expect(await waiting(), ['2026-01-31']);
      await expectLater(
        actions.schedules.confirm(id, day('2026-02-28'), expense('110')),
        refuses(ActionProblem.notWaiting),
      );
      await expectLater(
        actions.schedules.confirm(id, day('2026-02-27'), expense('110')),
        refuses(ActionProblem.notWaiting),
      );

      await actions.entries.delete(first.id);
      expect(await waiting(), ['2026-01-31', '2026-02-28']);
      final again = await actions.schedules.confirm(
        id,
        day('2026-02-28'),
        expense('120'),
      );
      expect(again.id, first.id);
      expect((await entries()).single.amount, e('120'));
    });

    test('undoing a delete also confirms the date again', () async {
      final id = await actions.schedules.add(bill());
      final due = day('2026-02-28');
      final entry = await actions.schedules.confirm(id, due, expense('110'));
      await actions.entries.delete(entry.id);
      await actions.schedules.skip(id, due);
      await actions.entries.restore(entry.id);
      expect(await waiting(), ['2026-01-31']);
      final event = (await actions.read.scheduleEvents.get()).single;
      expect(event.status, ScheduleEventStatus.confirmed);
      expect(event.entryId, entry.id);
    });

    test('a refused entry leaves the date waiting', () async {
      final id = await actions.schedules.add(bill());
      await expectLater(
        actions.schedules.confirm(id, day('2026-02-28'), expense('0')),
        throwsA(isA<EntriesRefused>()),
      );
      expect(await waiting(), ['2026-01-31', '2026-02-28']);
    });

    test('postponing and skipping can be undone', () async {
      final id = await actions.schedules.add(bill());
      final due = day('2026-02-28');
      await actions.schedules.postpone(id, due, day('2026-03-05'));
      expect(await waiting(), ['2026-01-31', '2026-03-05']);
      await actions.schedules.skip(id, due);
      expect(await waiting(), ['2026-01-31']);
      await actions.schedules.reset(id, due);
      expect(await waiting(), ['2026-01-31', '2026-02-28']);
    });

    test('automatic saving happens once, even after a delete', () async {
      await actions.schedules.add(bill(autoSave: true));
      final saved = await actions.schedules.saveAutomatic();
      expect(saved.map((entry) => '${entry.occurredOn}'), [
        '2026-01-31',
        '2026-02-28',
      ]);
      expect(await actions.schedules.saveAutomatic(), isEmpty);
      await actions.entries.delete(saved.first.id);
      expect(await actions.schedules.saveAutomatic(), isEmpty);
      expect(await entries(), hasLength(1));
    });

    test('automatic saving needs a fixed amount', () async {
      await expectLater(
        actions.schedules.add(bill(autoSave: true, mode: AmountMode.last)),
        refuses(ActionProblem.scheduleWrong),
      );
    });

    test('new dates cannot ask again for what was paid', () async {
      final id = await actions.schedules.add(bill());
      await actions.schedules.confirm(id, day('2026-02-28'), expense('100'));
      await expectLater(
        actions.schedules.edit(id, bill(start: '2026-02-05')),
        refuses(ActionProblem.scheduleStartTooEarly),
      );
      await actions.schedules.edit(id, bill(start: '2026-03-05'));
      expect(await waiting(), ['2026-03-05']);
    });
  });

  group('built-in categories', () {
    Future<List<Category>> categories() => actions.read.categories.get();

    Future<String> cardWallet() => actions.wallets.add(
      WalletInput(
        name: 'Card',
        type: WalletType.card,
        opening: e('500'),
        openingDate: day('2026-01-01'),
      ),
    );

    Future<void> transferWithFee(String card, {String? category}) =>
        actions.entries.add([
          EntryInput(
            kind: EntryKind.transfer,
            occurredOn: day('2026-03-10'),
            amount: e('200'),
            walletId: card,
            toWalletId: cash,
            toAmount: e('200'),
          ),
          expense('5', wallet: card, category: category),
        ]);

    test('a fee in the category makes it, once', () async {
      final card = await cardWallet();
      await transferWithFee(card, category: BuiltInCategory.transferFees);
      await transferWithFee(card, category: BuiltInCategory.transferFees);
      final found = (await categories()).where((c) => c.isBuiltIn).toList();
      expect(found.map((c) => c.id), [BuiltInCategory.transferFees]);
      expect(found.single.type, CategoryType.expense);
    });

    test('ensuring moves old fees into it, only the first time', () async {
      final card = await cardWallet();
      await transferWithFee(card);
      await actions.entries.add([expense('9')]);
      await actions.categories.ensureBuiltIn();
      Future<Map<String, String?>> categoryByAmount() async => {
        for (final entry in await entries())
          '${entry.kind.name} ${entry.amount.toDecimalString()}':
              entry.categoryId,
      };
      expect(await categoryByAmount(), {
        'transfer 200.00': null,
        'expense 5.00': BuiltInCategory.transferFees,
        'expense 9.00': null,
      });
      // The user takes the fee out of it. It stays out.
      final saved = await entries();
      final fee = saved.singleWhere((entry) => entry.amount == e('5'));
      final transfer = saved.singleWhere(
        (entry) => entry.kind == EntryKind.transfer,
      );
      await actions.entries.edit(fee.id, [
        EntryInput(
          id: fee.id,
          kind: EntryKind.expense,
          occurredOn: fee.occurredOn,
          amount: fee.amount,
          walletId: fee.walletId,
        ),
        EntryInput(
          id: transfer.id,
          kind: EntryKind.transfer,
          occurredOn: transfer.occurredOn,
          amount: transfer.amount,
          walletId: transfer.walletId,
          toWalletId: transfer.toWalletId,
          toAmount: transfer.toAmount,
        ),
      ]);
      await actions.categories.ensureBuiltIn();
      expect((await categoryByAmount())['expense 5.00'], isNull);
    });

    test('the user cannot change them', () async {
      await actions.categories.ensureBuiltIn();
      const id = BuiltInCategory.transferFees;
      final other = await actions.categories.add('Food', CategoryType.expense);
      for (final action in [
        () => actions.categories.edit(id, name: 'Fees', parentId: null),
        () => actions.categories.archive(id),
        () => actions.categories.delete(id),
        () => actions.categories.merge(id, other),
        () => actions.categories.merge(other, id),
        () => actions.categories.add('Sub', CategoryType.expense, parentId: id),
      ]) {
        await expectLater(action(), refuses(ActionProblem.builtInCategory));
      }
    });
  });
}
