import '../domain/calendar_date.dart';
import '../domain/models.dart';
import '../domain/money.dart';
import '../domain/reports.dart';
import 'text.dart';

/// Why something was filled in: [value] was chosen [uses] times for these
/// words.
typedef Learned<T> = ({T value, int uses});

/// What the user chose before for the same words. It is calculated from the
/// entries, so every device with the same entries remembers the same.
final class WordMemory {
  WordMemory({
    required Iterable<Entry> entries,
    required CategoryTree categories,
    required CalendarDate today,
  }) {
    for (final entry in entries) {
      if (entry.kind != EntryKind.expense && entry.kind != EntryKind.income) {
        continue;
      }
      final category = categories.resolve(entry.categoryId);
      final text = entry.note.isEmpty ? (category?.name ?? '') : entry.note;
      final written = writtenWords(text);
      final words = [for (final each in written) each.word];
      if (words.isEmpty) continue;
      for (final each in written) {
        _spellings[each.word] = each.written;
      }
      // A use counts half after half a year.
      final age = today.daysSince(entry.occurredOn);
      final use = _Use(
        entry: entry,
        categoryId: category?.id,
        weight: 180 / (180 + (age < 0 ? 0 : age)),
      );
      (_phrases[words.join(' ')] ??= []).add(use);
      for (final word in words.toSet()) {
        (_words[word] ??= []).add(use);
      }
    }
  }

  static const _leastUses = 3;
  static const _leastAgreement = 0.8;
  static const _usesForTypical = 5;

  final _phrases = <String, List<_Use>>{};
  final _words = <String, List<_Use>>{};
  final _spellings = <String, String>{};

  /// The words that were used often enough to teach something, and how the
  /// user writes them.
  late final knownWords = {
    for (final MapEntry(key: word, value: uses) in _words.entries)
      if (uses.length >= _leastUses) word: _spellings[word]!,
  };

  bool knows(String word) => _words.containsKey(word);

  Learned<EntryKind>? kind(List<String> words) =>
      _learned(words, (use) => use.entry.kind);

  Learned<String>? category(List<String> words, EntryKind kind) => _learned(
    words,
    (use) => use.categoryId,
    where: (use) => use.entry.kind == kind,
  );

  Learned<String>? person(List<String> words, EntryKind kind) => _learned(
    words,
    (use) => use.entry.personId,
    where: (use) => use.entry.kind == kind,
  );

  Learned<String>? wallet(List<String> words, Currency currency) => _learned(
    words,
    (use) => use.entry.walletId,
    // Imported history has no wallet, which is not a choice.
    where: (use) =>
        use.entry.walletId != null && use.entry.amount.currency == currency,
  );

  /// The middle amount of the earlier entries with the same words, or null if
  /// there are too few.
  Money? typicalAmount(List<String> words, EntryKind kind, Currency currency) {
    bool isLike(_Use use) =>
        use.entry.kind == kind && use.entry.amount.currency == currency;
    for (final uses in [
      _phrases[words.join(' ')],
      for (final word in words) _words[word],
    ]) {
      final amounts = [
        for (final use in uses ?? const <_Use>[])
          if (isLike(use)) use.entry.amount.minor,
      ]..sort();
      if (amounts.length < _usesForTypical) continue;
      return Money(amounts[amounts.length ~/ 2], currency);
    }
    return null;
  }

  /// The same words together decide first. Single words decide only if none
  /// of them contradicts another.
  Learned<T>? _learned<T extends Object>(
    List<String> words,
    T? Function(_Use use) choice, {
    bool Function(_Use use)? where,
  }) {
    final whole = _agreed(_phrases[words.join(' ')], choice, where);
    if (whole != null) return whole;
    Learned<T>? best;
    for (final word in words.toSet()) {
      final found = _agreed(_words[word], choice, where);
      if (found == null) continue;
      if (best != null && best.value != found.value) return null;
      if (best == null || found.uses > best.uses) best = found;
    }
    return best;
  }

  Learned<T>? _agreed<T extends Object>(
    List<_Use>? uses,
    T? Function(_Use use) choice,
    bool Function(_Use use)? where,
  ) {
    var total = 0.0;
    final weights = <T, double>{};
    final counts = <T, int>{};
    for (final use in uses ?? const <_Use>[]) {
      if (where != null && !where(use)) continue;
      total += use.weight;
      final value = choice(use);
      if (value == null) continue;
      weights[value] = (weights[value] ?? 0) + use.weight;
      counts[value] = (counts[value] ?? 0) + 1;
    }
    for (final MapEntry(key: value, value: weight) in weights.entries) {
      final count = counts[value]!;
      if (count >= _leastUses && weight >= _leastAgreement * total) {
        return (value: value, uses: count);
      }
    }
    return null;
  }
}

final class _Use {
  const _Use({
    required this.entry,
    required this.categoryId,
    required this.weight,
  });

  final Entry entry;
  final String? categoryId;
  final double weight;
}

/// Words that say nothing about an entry, as they are compared.
const emptyWords = {'في', 'من', 'على', 'علي', 'مع', 'الي', 'او', 'و', 'ال'};

/// The words of [text] as they are compared, without numbers, signs and words
/// that say nothing.
List<String> wordsOf(String text) => [
  for (final each in writtenWords(text)) each.word,
];

/// The same words, and how each one is written in [text].
List<({String word, String written})> writtenWords(String text) => [
  for (final match in RegExp(r'[\p{L}\p{M}]+', unicode: true).allMatches(text))
    if (comparable(match[0]!) case final word
        when word.length > 1 && !emptyWords.contains(word))
      (word: withoutArticle(word), written: match[0]!),
];

/// [word] without `ال`, if enough of it is left.
String withoutArticle(String word) =>
    word.startsWith('ال') && word.length > 4 ? word.substring(2) : word;
