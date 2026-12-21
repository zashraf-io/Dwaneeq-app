import '../domain/calendar_date.dart';
import '../domain/models.dart';
import '../domain/money.dart';
import '../domain/reports.dart';
import 'text.dart';
import 'word_memory.dart';

/// Why a line must be looked at before it is saved.
enum NoteDoubt {
  noAmount,

  /// There is more than one number, so the amount can be another one.
  severalNumbers,

  /// A currency that the app does not have.
  unknownCurrency,

  /// No wallet has this currency.
  noWallet,

  /// It may be a refund, a debt or a transfer.
  movesMoney,

  /// Earlier entries with these words were income.
  maybeIncome,

  /// Much more or much less than usual for these words.
  unusualAmount,

  /// The date above it cannot be read, or is far from the others.
  date,
}

/// One line of the user's notes, read as an entry.
final class NoteLine {
  const NoteLine({
    required this.text,
    required this.kind,
    required this.date,
    required this.amount,
    required this.currency,
    required this.note,
    required this.categoryId,
    required this.categoryUses,
    required this.personId,
    required this.walletId,
    required this.typicalAmount,
    required this.doubts,
    required this.spelling,
  });

  /// What the user wrote.
  final String text;

  /// Expense or income.
  final EntryKind kind;

  /// Null if no date was written above it.
  final CalendarDate? date;
  final Money? amount;

  /// Also known if there is no amount.
  final Currency currency;

  /// The text without what was already read from it.
  final String note;
  final String? categoryId;

  /// How often the user chose [categoryId] for these words. Null if its name
  /// was written.
  final int? categoryUses;
  final String? personId;
  final String? walletId;
  final Money? typicalAmount;
  final Set<NoteDoubt> doubts;

  /// A known word that was probably meant, if nothing else was found.
  final ({String typed, String meant})? spelling;
}

/// Reads notes such as this, where a date is for all lines below it:
///
/// ```
/// 18/11
/// 100 دخل مصروف
/// 76ج مواصلات
/// ```
final class NoteReader {
  NoteReader({
    required this.today,
    required this.baseCurrency,
    required Iterable<Wallet> wallets,
    required this.categories,
    required Iterable<Category> allCategories,
    required Iterable<Person> people,
    required Iterable<Entry> entries,
    this.isReportOnly = false,
  }) : _wallets = [
         for (final wallet in wallets)
           if (!wallet.isArchived) wallet,
       ],
       _allCategories = [
         for (final category in allCategories)
           if (!category.isArchived && category.mergedIntoId == null) category,
       ],
       _people = [
         for (final person in people)
           if (!person.isArchived) person,
       ],
       _memory = WordMemory(
         entries: entries,
         categories: categories,
         today: today,
       );

  final CalendarDate today;
  final Currency baseCurrency;
  final CategoryTree categories;

  /// Old notes, which count in reports and in no wallet.
  final bool isReportOnly;

  final List<Wallet> _wallets;
  final List<Category> _allCategories;
  final List<Person> _people;
  final WordMemory _memory;

  List<NoteLine> read(String text) {
    final lines = <NoteLine>[];
    CalendarDate? date;
    var isDateUnsure = false;
    for (final line in text.split('\n')) {
      if (line.trim().isEmpty) continue;
      switch (_dateLine(line)) {
        case null:
          lines.add(_line(line.trim(), date, isDateUnsure));
        case (date: null):
          isDateUnsure = true;
        case (date: final found?):
          // Notes go forward in time, so a jump is probably a typing mistake.
          isDateUnsure = date == null
              ? today.daysSince(found) > 180
              : found < date || found.daysSince(date) > 31;
          date = found;
      }
    }
    return lines;
  }

  /// Null if [line] is not a date. Otherwise its date, or null if there is no
  /// such day.
  ({CalendarDate? date})? _dateLine(String line) {
    var text = comparable(line);
    CalendarDate? date;
    final numbers = _dateNumbers.firstMatch(text);
    final named = numbers == null ? _dateNamed.firstMatch(text) : null;
    final word = numbers == null && named == null
        ? _dayWords.entries.where((day) => text.contains(day.key)).firstOrNull
        : null;
    if (numbers != null) {
      final isYearFirst = numbers[1] != null;
      date = _day(
        isYearFirst ? numbers[3]! : numbers[4]!,
        isYearFirst ? numbers[2]! : numbers[5]!,
        isYearFirst ? numbers[1] : numbers[6],
      );
      text = text.replaceRange(numbers.start, numbers.end, ' ');
    } else if (named != null) {
      // "50 مايو" is a price and a swimsuit.
      if (int.parse(named[1]!) > 31) return null;
      date = _day(named[1]!, '${_months[named[2]]}', named[3]);
      text = text.replaceRange(named.start, named.end, ' ');
    } else if (word != null) {
      date = today.addDays(word.value);
      text = text.replaceFirst(word.key, ' ');
    } else {
      return null;
    }
    // "1/2 كيلو" is not a date, so only words about dates can be beside it.
    if (text.contains(RegExp(r'\d'))) return null;
    final isOnlyDate = RegExp(
      r'[\p{L}\p{M}]+',
      unicode: true,
    ).allMatches(text).every((match) => _besideDates.contains(match[0]));
    return isOnlyDate ? (date: date) : null;
  }

  CalendarDate? _day(String dayText, String monthText, String? yearText) {
    final day = int.parse(dayText);
    final month = int.parse(monthText);
    CalendarDate? inYear(int year) {
      try {
        return CalendarDate(year, month, day);
      } on ArgumentError {
        return null;
      }
    }

    if (yearText != null) {
      final year = int.parse(yearText);
      final date = inYear(year < 100 ? 2000 + year : year);
      return date == null || date > today ? null : date;
    }
    // Back to the last 29 February.
    for (var year = today.year; year > today.year - 9; year--) {
      final date = inYear(year);
      if (date != null && date <= today) return date;
    }
    return null;
  }

  NoteLine _line(
    String original,
    CalendarDate? date,
    bool isDateUnsure, {
    bool canCorrect = true,
  }) {
    final doubts = <NoteDoubt>{if (isDateUnsure) NoteDoubt.date};
    final text = westernDigits(original);

    final numbers = _numbers.allMatches(text).toList();
    final marked = numbers.where((number) => _currencyText(number) != null);
    final chosen = marked.firstOrNull ?? numbers.firstOrNull;
    if (numbers.length > 1) doubts.add(NoteDoubt.severalNumbers);

    final currencyText = chosen == null ? null : _currencyText(chosen);
    final known = currencyText == null ? null : _currencyOf(currencyText);
    final currency = known ?? baseCurrency;
    if ((currencyText != null && known == null) ||
        _unknownCurrency.hasMatch(text.toLowerCase())) {
      doubts.add(NoteDoubt.unknownCurrency);
    }

    Money? amount;
    if (chosen != null) {
      try {
        amount = Money.parse(
          '0${chosen.namedGroup('number')!.replaceAll(',', '')}',
          currency,
        );
        if (!amount.isPositive) amount = null;
      } on FormatException {
        // Such as 1.500, which can be one and a half or one thousand five
        // hundred.
        amount = null;
      }
      // The number may be a date, a weight or a percentage. "جم" is also
      // grams.
      final before = text.substring(0, chosen.start);
      final after = text.substring(chosen.end);
      if (before.endsWith('-') ||
          before.trimRight().endsWith('/') ||
          after.startsWith(_unit) ||
          currencyText == 'جم') {
        doubts.add(NoteDoubt.severalNumbers);
      }
    }
    if (amount == null) doubts.add(NoteDoubt.noAmount);

    final rest = chosen == null
        ? text
        : '${text.substring(0, chosen.start)} ${text.substring(chosen.end)}';
    final saysIncome = _incomeWord.hasMatch(_spaced(rest));
    final note = rest
        .replaceFirst(_incomeInNote, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^[\s،,.:؛;\-–]+|[\s،,:؛;\-–]+$'), '');

    final words = wordsOf(note);
    final spaced = _spaced(note);

    if (_dayWords.entries.any(
      (day) => day.value != 0 && spaced.contains(' ${day.key} '),
    )) {
      doubts.add(NoteDoubt.date);
    }
    var kind = saysIncome ? EntryKind.income : EntryKind.expense;
    if (!saysIncome) {
      final usual = _memory.kind(words);
      if (usual?.value == EntryKind.income ||
          words.any(_maybeIncomeWords.contains)) {
        kind = EntryKind.income;
        doubts.add(NoteDoubt.maybeIncome);
      }
    }
    // A fee for a transfer is an ordinary expense.
    if (!words.any(_feeWords.contains) && words.any(_movesMoney)) {
      doubts.add(NoteDoubt.movesMoney);
    }

    final category = _category(spaced, words, kind);
    final personId =
        _personIn(spaced)?.id ??
        _stillActive(_memory.person(words, kind)?.value, _people, (p) => p.id);
    final walletId = isReportOnly ? null : _walletFor(spaced, words, currency);
    if (walletId == null && !isReportOnly) doubts.add(NoteDoubt.noWallet);

    Money? typical;
    if (amount != null) {
      typical = _memory.typicalAmount(words, kind, currency);
      if (typical != null &&
          (amount.minor > 3 * typical.minor ||
              amount.minor * 3 < typical.minor)) {
        doubts.add(NoteDoubt.unusualAmount);
      }
    }

    return NoteLine(
      text: original,
      kind: kind,
      date: date,
      amount: amount,
      currency: currency,
      note: note,
      categoryId: category?.id,
      categoryUses: category?.uses,
      personId: personId,
      walletId: walletId,
      typicalAmount: typical,
      doubts: doubts,
      spelling: category == null && personId == null && canCorrect
          ? _spelling(words, kind)
          : null,
    );
  }

  /// [line] read again with the suggested spelling.
  NoteLine corrected(NoteLine line) {
    final spelling = line.spelling;
    if (spelling == null) return line;
    final text = line.text.replaceAllMapped(
      RegExp(r'[\p{L}\p{M}]+', unicode: true),
      (match) => wordsOf(match[0]!).firstOrNull == spelling.typed
          ? spelling.meant
          : match[0]!,
    );
    return _line(
      text,
      line.date,
      line.doubts.contains(NoteDoubt.date),
      canCorrect: false,
    );
  }

  ({String id, int? uses})? _category(
    String spaced,
    List<String> words,
    EntryKind kind,
  ) {
    final written =
        [
          for (final (category, pattern) in _categoryPatterns)
            if (category.type == kind.categoryType && pattern.hasMatch(spaced))
              category,
        ]..sort((a, b) {
          // The most exact name wins: a subcategory, then a longer name.
          final byLevel =
              (a.parentId == null ? 1 : 0) - (b.parentId == null ? 1 : 0);
          return byLevel != 0
              ? byLevel
              : b.name.length.compareTo(a.name.length);
        });
    final named = written.firstOrNull;
    final learned = _memory.category(words, kind);
    final learnedId = _stillActive(
      learned?.value,
      _allCategories,
      (category) => category.id,
    );
    if (named != null && categories.resolve(learnedId)?.parentId != named.id) {
      return (id: named.id, uses: null);
    }
    if (learnedId != null) return (id: learnedId, uses: learned!.uses);
    // Nothing else fits a line that is about a fee. This leaves out the word
    // for "expenses", which is too common.
    if (kind == EntryKind.expense && words.any(_transferFeeWords.contains)) {
      return (id: BuiltInCategory.transferFees, uses: null);
    }
    return null;
  }

  late final _categoryPatterns = [
    for (final category in _allCategories) (category, _named(category.name)),
  ];

  /// Longer names first, so the most exact one is found.
  late final _personPatterns = [
    for (final person in _people)
      for (final name in [person.name, ...person.aliases])
        (person: person, length: name.length, pattern: _personNamed(name)),
  ]..sort((a, b) => b.length.compareTo(a.length));

  Person? _personIn(String spaced) => _personPatterns
      .where((each) => each.pattern.hasMatch(spaced))
      .firstOrNull
      ?.person;

  String? _walletFor(String spaced, List<String> words, Currency currency) {
    final fitting = [
      for (final wallet in _wallets)
        if (wallet.currency == currency) wallet,
    ];
    final written = fitting.where(
      (wallet) => _named(wallet.name).hasMatch(spaced),
    );
    return written.firstOrNull?.id ??
        _stillActive(
          _memory.wallet(words, currency)?.value,
          fitting,
          (wallet) => wallet.id,
        ) ??
        fitting.where((wallet) => wallet.isDefault).firstOrNull?.id ??
        (fitting.length == 1 ? fitting.single.id : null);
  }

  final _knownWords = <EntryKind, Map<String, String>>{};

  /// [meant] is written as the user writes it.
  ({String typed, String meant})? _spelling(
    List<String> words,
    EntryKind kind,
  ) {
    final known = _knownWords[kind] ??= {
      ..._memory.knownWords,
      for (final name in [
        for (final category in _allCategories)
          if (category.type == kind.categoryType) category.name,
        for (final person in _people) person.name,
      ])
        for (final (:word, :written) in writtenWords(name)) word: written,
    };
    for (final word in words) {
      if (known.containsKey(word) || _memory.knows(word)) continue;
      for (final meant in known.entries) {
        if (isProbablySame(word, meant.key)) {
          return (typed: word, meant: meant.value);
        }
      }
    }
    return null;
  }
}

String? _stillActive<T>(
  String? id,
  Iterable<T> items,
  String Function(T item) idOf,
) => items.any((item) => idOf(item) == id) ? id : null;

/// Finds [name] as whole words in [_spaced] text, also with or without `ال`.
RegExp _named(String name) {
  final wanted = withoutArticle(_spaced(name).trim());
  if (wanted.isEmpty) return _nothing;
  return RegExp(' و?(?:ال|لل|بال)?${RegExp.escape(wanted)} ');
}

/// Finds a person's [name] in [_spaced] text, also as in `لأحمد`.
RegExp _personNamed(String name) {
  final wanted = _spaced(name).trim();
  if (wanted.isEmpty) return _nothing;
  // "علي" is also how many people write "على".
  final prefix = emptyWords.contains(wanted)
      ? '(?:و?ل|من |مع )'
      : '(?:و?[لب]|و)?';
  return RegExp(' $prefix${RegExp.escape(wanted)} ');
}

final _nothing = RegExp(r'(?!)');

/// [text] as it is compared, with one space around every word.
String _spaced(String text) =>
    ' ${comparable(text).replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true), ' ').trim()} ';

String? _currencyText(RegExpMatch number) =>
    number.namedGroup('after') ?? number.namedGroup('before');

Currency? _currencyOf(String text) {
  final word = comparable(text).replaceAll(RegExp(r'[.\s]'), '');
  for (final MapEntry(key: currency, value: words) in _currencyWords.entries) {
    if (words.contains(word)) return currency;
  }
  return null;
}

/// As they are compared, without dots and spaces.
final _currencyWords = {
  Currency.egp: {
    'ج',
    'جم',
    'جنيه',
    'جنيهات',
    'جنيها',
    'egp',
    'le', 'pound',
    'pounds', //
  },
  Currency.usd: {r'$', 'دولار', 'دولارات', 'usd', 'dollar', 'dollars'},
  Currency.sar: {'ريال', 'ريالات', 'sar'},
  Currency.aed: {'درهم', 'دراهم', 'aed'},
  Currency.eur: {'€', 'يورو', 'eur', 'euro', 'euros'},
  Currency.gbp: {'£', 'استرليني', 'gbp'},
  Currency.kwd: {'kwd', 'ديناركويتي'},
};

const _signs = r'[$€£]';
const _afterWords =
    r'جنيهات|جنيها|جنيه|جنية|ج\.?\s?م\.?|ج\.?|دولارات|دولار|ريالات|ريال|دراهم'
    r'|درهم|يورو|استرليني|دينار كويتي|egp|l\.?e\.?|pounds?|usd|dollars?|sar'
    r'|aed|eur|euros?|gbp|kwd';

/// A number with the currency before or after it. The comma of `1,500` is
/// part of it, and that of `10, 3` is not.
final _numbers = RegExp(
  '(?:(?<before>$_signs|(?<![\\p{L}\\p{M}])(?:egp|usd|sar|aed|eur|gbp|kwd|ج))\\s*)?'
  r'(?<number>\d{1,3}(?:,\d{3})+(?![\d])(?:\.\d+)?|\d*\.\d+|\d+)'
  '(?:\\s*(?<after>$_signs|(?:$_afterWords)(?![\\p{L}\\p{M}])))?',
  unicode: true,
  caseSensitive: false,
);

final _unknownCurrency = RegExp(
  r'[₺¥₽₹₪]|(?<![\p{L}])(?:ليره|ليرة|روبل|ين|يوان|روبيه|روبية|دينار(?! كويتي)|شيكل'
  r'|lira|yen|yuan|rupees?|cny|jpy|inr|chf|cad|aud|usdt|btc)(?![\p{L}])',
  unicode: true,
);

/// Directly after a number that is not an amount of money.
final _unit = RegExp(
  r'\s*(?:%|/|[-–]\s?\d|:|(?:كيلو|كجم|كج|جرام|لتر|متر|سم|kg|g|gm|ml|km)(?![\p{L}\p{M}]))',
  unicode: true,
);

final _incomeWord = RegExp(' (?:دخل|income) ');
final _incomeInNote = RegExp(
  r'(?<![\p{L}\p{M}])(?:دخل|income)(?![\p{L}\p{M}])',
  unicode: true,
  caseSensitive: false,
);

const _maybeIncomeWords = {
  'مرتب', 'راتب', 'قبضت', 'استلمت', 'جالي', 'جاني', 'ارباح', //
  'salary', 'received', 'earned',
};

const _transferFeeWords = {'رسوم', 'عموله', 'fee', 'fees', 'commission'};

const _feeWords = {'رسوم', 'عموله', 'مصاريف', 'fee', 'fees', 'commission'};

/// Whether [word] is about a refund, a debt or a transfer.
bool _movesMoney(String word) =>
    _movingStarts.any(word.startsWith) ||
    _movingWords.contains(word) ||
    ((word.startsWith('و') || word.startsWith('ل')) &&
        _movingWords.contains(word.substring(1)));

const _movingStarts = {
  'استرد',
  'مسترد',
  'مرتجع',
  'سلف',
  'استلف',
  'اتسلف',
  'تحويل',
  'حولت',
  'اتحول',
  'سحب',
  'ايداع',
  'تسديد',
  'سددت',
  'refund',
  'lend',
  'lent',
  'borrow',
  'transfer',
  'withdraw',
  'repay',
  'repaid',
  'loan',
  'debt',
};

const _movingWords = {
  'دين',
  'ديون',
  'ادين',
  'رجعت',
  'رجع',
  'ترجيع',
  'رجوع',
  'امانه',
  'فلوس',
  'money', //
};

/// `2026-11-18`, `18/11`, `18-11-2026`.
final _dateNumbers = RegExp(
  r'(?<!\d)(?:(\d{4})\s?[/-]\s?(\d{1,2})\s?[/-]\s?(\d{1,2})'
  r'|(\d{1,2})\s?[/\\-]\s?(\d{1,2})(?:\s?[/\\-]\s?(\d{4}|\d{2}))?)(?![\d])',
);

/// `18 نوفمبر`, `18 november 2026`.
final _dateNamed = RegExp(
  '(?<!\\d)(\\d{1,2})\\s*(${_months.keys.join('|')})(?:\\s+(\\d{4}))?'
  r'(?![\p{L}\p{M}\d])',
  unicode: true,
);

const _months = {
  'يناير': 1, 'فبراير': 2, 'مارس': 3, 'ابريل': 4, 'مايو': 5, 'يونيو': 6, //
  'يونيه': 6, 'يوليو': 7, 'يوليه': 7, 'اغسطس': 8, 'سبتمبر': 9, 'اكتوبر': 10,
  'نوفمبر': 11, 'ديسمبر': 12,
  'january': 1, 'february': 2, 'march': 3, 'april': 4, 'may': 5, 'june': 6,
  'july': 7, 'august': 8, 'september': 9, 'october': 10, 'november': 11,
  'december': 12, 'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'jun': 6, 'jul': 7,
  'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
};

/// As they are compared.
const _dayWords = {
  'اول امبارح': -2,
  'اول امس': -2,
  'امبارح': -1,
  'امس': -1,
  'yesterday': -1,
  'النهارده': 0,
  'انهارده': 0,
  'اليوم': 0,
  'today': 0,
};

const _besideDates = {
  'نفقات', 'نفقه', 'مصاريف', 'مصروفات', 'يوم', 'تاريخ', 'حساب', 'حسابات', //
  'السبت', 'الاحد', 'الاثنين', 'الاتنين', 'الثلاثاء', 'التلات', 'الاربعاء',
  'الاربع', 'الخميس', 'الجمعه',
  'expenses', 'spending', 'date', 'day', 'on',
  'saturday', 'sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday',
};
