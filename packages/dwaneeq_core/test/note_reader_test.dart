import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

/// All notes here are invented.
void main() {
  final wallets = [
    wallet('cash'),
    Wallet(
      id: 'paypal',
      name: 'PayPal',
      type: WalletType.online,
      opening: const Money.zero(usd),
      openingDate: day('2026-01-01'),
    ),
  ];
  Category category(
    String id,
    String name, {
    CategoryType type = CategoryType.expense,
    String? parent,
  }) => Category(id: id, name: name, type: type, parentId: parent);
  final categories = [
    category('food', 'طعام'),
    category('coffee', 'قهوة', parent: 'food'),
    category('transport', 'مواصلات'),
    category('college', 'الكلية'),
    category('pocket', 'مصروف البيت', type: CategoryType.income),
  ];
  final people = [
    Person(id: 'ahmed', name: 'أحمد سمير', aliases: const ['أحمد']),
    Person(id: 'ali', name: 'علي'),
  ];

  NoteReader reader({
    List<Entry> entries = const [],
    bool isReportOnly = false,
  }) => NoteReader(
    today: day('2026-03-15'),
    baseCurrency: egp,
    wallets: [
      for (final each in wallets)
        Wallet(
          id: each.id,
          name: each.name,
          type: each.type,
          opening: each.opening,
          openingDate: each.openingDate,
          isDefault: each.id == 'cash',
        ),
    ],
    categories: CategoryTree(categories),
    allCategories: categories,
    people: people,
    entries: entries,
    isReportOnly: isReportOnly,
  );

  NoteLine one(
    String text, {
    List<Entry> entries = const [],
    bool isReportOnly = false,
  }) => reader(entries: entries, isReportOnly: isReportOnly).read(text).single;

  Entry noted(
    String note,
    String amount, {
    String? category,
    EntryKind kind = EntryKind.expense,
    String? person,
    String on = '2026-03-01',
    String? wallet = 'cash',
  }) => Entry(
    id: 'x',
    kind: kind,
    occurredOn: day(on),
    createdAt: DateTime.utc(2026),
    amount: e(amount),
    walletId: wallet,
    categoryId: category,
    personId: person,
    note: note,
  );

  group('a clear line', () {
    for (final (text, amount, note) in [
      ('76ج مواصلات', '76', 'مواصلات'),
      ('76 مواصلات', '76', 'مواصلات'),
      ('٧٦ ج مواصلات', '76', 'مواصلات'),
      ('8.5 طباعة ملزمة', '8.5', 'طباعة ملزمة'),
      ('٨٫٥ج طباعة ملزمة', '8.5', 'طباعة ملزمة'),
      ('.5ج كيس', '0.5', 'كيس'),
      ('1,500ج لابتوب', '1500', 'لابتوب'),
      ('20 جنيه قهوة', '20', 'قهوة'),
      ('20 ج.م. قهوة', '20', 'قهوة'),
      ('20 جبنة', '20', 'جبنة'),
      ('قهوة 20ج', '20', 'قهوة'),
      ('قهوة، 20', '20', 'قهوة'),
      ('- 20ج قهوة', '20', 'قهوة'),
      ('20ج طعام، علبة فول', '20', 'طعام، علبة فول'),
      ('EGP 20 coffee', '20', 'coffee'),
      ('5 رسوم تحويل', '5', 'رسوم تحويل'),
    ]) {
      test('"$text" is $amount', () {
        final line = one(text);
        expect(line.amount, e(amount));
        expect(line.note, note);
        expect(line.kind, EntryKind.expense);
        expect(line.walletId, 'cash');
        expect(line.doubts, isEmpty);
        expect(line.text, text);
      });
    }
  });

  group('income', () {
    for (final text in ['100ج دخل هدية', '100دخل هدية', 'دخل 100ج، هدية']) {
      test('"$text" is read with and without spaces', () {
        final line = one(text);
        expect(line.kind, EntryKind.income);
        expect(line.amount, e('100'));
        expect(line.note, 'هدية');
        expect(line.doubts, isEmpty);
      });
    }

    test('is suspected if the words were income before', () {
      final line = one(
        '100 مصروف',
        entries: [
          for (var i = 0; i < 4; i++)
            noted('مصروف', '100', kind: EntryKind.income),
        ],
      );
      expect(line.kind, EntryKind.income);
      expect(line.doubts, {NoteDoubt.maybeIncome});
    });
  });

  test('another currency goes to its wallet', () {
    for (final text in [r'$20 hosting', r'20$ hosting', '20 دولار hosting']) {
      final line = one(text);
      expect(line.amount, d('20'), reason: text);
      expect(line.walletId, 'paypal');
      expect(line.doubts, isEmpty);
    }
    expect(one('20€ book').doubts, {NoteDoubt.noWallet});
    expect(one('20€ book', isReportOnly: true).doubts, isEmpty);
    expect(one('20€ book', isReportOnly: true).walletId, isNull);
  });

  group('a doubt is raised for', () {
    for (final (text, doubt) in [
      ('قهوة', NoteDoubt.noAmount),
      ('1.500ج لابتوب', NoteDoubt.noAmount),
      ('0ج قهوة', NoteDoubt.noAmount),
      ('10ج، 3 أقلام', NoteDoubt.severalNumbers),
      ('20ج هدية (15 + 5)', NoteDoubt.severalNumbers),
      ('8,5 ورق', NoteDoubt.severalNumbers),
      ('2 كيلو طماطم', NoteDoubt.severalNumbers),
      ('250جم جبنة', NoteDoubt.severalNumbers),
      ('1/2 كيلو لحمة', NoteDoubt.severalNumbers),
      ('12/3 50ج قهوة', NoteDoubt.severalNumbers),
      ('-50 قهوة', NoteDoubt.severalNumbers),
      ('50% خصم', NoteDoubt.severalNumbers),
      ('50 ليرة قهوة', NoteDoubt.unknownCurrency),
      ('40ج استرداد من أحمد', NoteDoubt.movesMoney),
      ('دخل 40ج، استرداد من أحمد', NoteDoubt.movesMoney),
      ('200 سلفة لأحمد', NoteDoubt.movesMoney),
      ('300 تحويل فوري', NoteDoubt.movesMoney),
      ('300 سحب', NoteDoubt.movesMoney),
      ('3000 مرتب', NoteDoubt.maybeIncome),
      ('20 قهوة امبارح', NoteDoubt.date),
    ]) {
      test('"$text"', () => expect(one(text).doubts, contains(doubt)));
    }
  });

  group('a date', () {
    for (final (text, date) in [
      ('12/3', '2026-03-12'),
      ('نفقات 12/3', '2026-03-12'),
      ('نفقات12/3', '2026-03-12'),
      ('نفقات ١٢/٣:', '2026-03-12'),
      ('12-3-2026', '2026-03-12'),
      ('12/3/26', '2026-03-12'),
      ('2026-03-12', '2026-03-12'),
      ('الخميس 12/3', '2026-03-12'),
      ('12 مارس', '2026-03-12'),
      ('12 March', '2026-03-12'),
      ('امبارح', '2026-03-14'),
      ('أول امبارح', '2026-03-13'),
      ('today', '2026-03-15'),
    ]) {
      test('"$text" is for the lines below it', () {
        final line = one('$text\n20ج قهوة');
        expect(line.date, day(date));
        expect(line.doubts, isEmpty);
      });
    }

    test('without a year is the latest past one', () {
      expect(one('20/11\n20ج قهوة').date, day('2025-11-20'));
      expect(one('29/2\n20ج قهوة').date, day('2024-02-29'));
      expect(one('20ج قهوة').date, isNull);
    });

    test('continues until the next one', () {
      final lines = reader().read('''
نفقات 12/3
20ج قهوة

76ج مواصلات
نفقات 13/3
5ج ورق
''');
      expect(lines.map((line) => '${line.date!.day} ${line.amount!.minor}'), [
        '12 2000',
        '12 7600',
        '13 500',
      ]);
      expect(lines.expand((line) => line.doubts), isEmpty);
    });

    test('that does not exist or jumps is pointed out', () {
      for (final text in [
        'نفقات 31/2\n20ج قهوة',
        '16/3\n20ج قهوة',
        '12/3/2027\n20ج قهوة',
        '12/3\n11/3\n20ج قهوة',
        '12/1\n12/3\n20ج قهوة',
      ]) {
        expect(reader().read(text).single.doubts, {
          NoteDoubt.date,
        }, reason: text);
      }
    });

    test('is not seen in a price', () {
      final line = one('50 مايو');
      expect(line.amount, e('50'));
      expect(line.note, 'مايو');
    });
  });

  group('the category', () {
    test('is found by its name, the exact one first', () {
      expect(one('20ج قهوة').categoryId, 'coffee');
      expect(one('20ج طعام').categoryId, 'food');
      expect(one('20 طعام وقهوة').categoryId, 'coffee');
      expect(one('20 مصاريف كلية').categoryId, 'college');
      // The name of another type does not count.
      expect(one('100 دخل قهوة').categoryId, isNull);
      expect(one('20ج شيء آخر').categoryId, isNull);
    });

    test('is transfer fees for a line about a fee, if nothing else fits', () {
      for (final text in ['5 رسوم تحويل', '5 عمولة', '5 bank fee']) {
        expect(
          one(text).categoryId,
          BuiltInCategory.transferFees,
          reason: text,
        );
      }
      // A named category wins. So does money that is not spent.
      expect(one('5 عمولة قهوة').categoryId, 'coffee');
      expect(one('100 دخل fee').categoryId, isNull);
      // "Expenses" is too common to mean a fee.
      expect(one('20 مصاريف').categoryId, isNull);
    });

    test('is learned from three equal choices', () {
      List<Entry> times(int count, [String category = 'transport']) => [
        for (var i = 0; i < count; i++) noted('أوبر', '50', category: category),
      ];
      expect(one('50 اوبر', entries: times(2)).categoryId, isNull);
      final line = one('50 اوبر للبيت', entries: times(3));
      expect(line.categoryId, 'transport');
      expect(line.categoryUses, 3);
      // Three of five is not enough.
      expect(
        one('50 اوبر', entries: [...times(3), ...times(2, 'food')]).categoryId,
        isNull,
      );
    });

    test('is left open if the words disagree', () {
      final entries = [
        for (var i = 0; i < 3; i++) ...[
          noted('أوبر', '50', category: 'transport'),
          noted('فطار', '50', category: 'food'),
        ],
      ];
      expect(one('50 فطار اوبر', entries: entries).categoryId, isNull);
    });
  });

  group('a person', () {
    test('is found with a prefix and by another spelling', () {
      for (final text in ['50 لأحمد', '50 لاحمد سمير', '50 هدية من احمد']) {
        expect(one(text).personId, 'ahmed', reason: text);
      }
      expect(one('50 قهوة').personId, isNull);
    });

    test('is not confused with a preposition', () {
      expect(one('50 قعدة على القهوة').personId, isNull);
      expect(one('50 لعلي').personId, 'ali');
    });
  });

  test('a wrong letter is suggested and not corrected by itself', () {
    final notes = reader();
    final line = notes.read('76ج مواصلت').single;
    expect(line.categoryId, isNull);
    expect(line.spelling, (typed: 'مواصلت', meant: 'مواصلات'));
    final corrected = notes.corrected(line);
    expect(corrected.categoryId, 'transport');
    expect(corrected.note, 'مواصلات');
    expect(corrected.amount, e('76'));
    expect(corrected.spelling, isNull);
  });

  test('an unusual amount is pointed out after five uses', () {
    List<Entry> times(int count) => [
      for (var i = 0; i < count; i++)
        noted('مواصلات', '76', category: 'transport'),
    ];
    expect(one('760ج مواصلات', entries: times(4)).doubts, isEmpty);
    for (final amount in ['760', '7.6']) {
      final line = one('$amountج مواصلات', entries: times(5));
      expect(line.doubts, {NoteDoubt.unusualAmount});
      expect(line.typicalAmount, e('76'));
    }
    expect(one('100ج مواصلات', entries: times(5)).doubts, isEmpty);
  });
}
