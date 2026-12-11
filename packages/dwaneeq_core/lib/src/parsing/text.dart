/// [text] with Arabic and Persian digits and separators made Western.
String westernDigits(String text) =>
    text.replaceAllMapped(RegExp('[٠-٩۰-۹٫٬]'), (match) {
      final character = match[0]!;
      if (character == '٫') return '.';
      if (character == '٬') return ',';
      final code = character.codeUnitAt(0);
      return '${code - (code >= 0x6F0 ? 0x6F0 : 0x660)}';
    });

/// [text] as it is compared, so different spellings of one word match. It is
/// never shown or stored.
String comparable(String text) => westernDigits(text)
    .toLowerCase()
    // Diacritics and tatweel.
    .replaceAll(RegExp('[ً-ٰٟـ]'), '')
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Whether [a] is probably [b] with a typing mistake. Short words must be
/// equal, because they are too easily confused.
bool isProbablySame(String a, String b) {
  final (x, y) = (comparable(a), comparable(b));
  if (x == y) return true;
  final shorter = x.length < y.length ? x.length : y.length;
  if (shorter < 4) return false;
  return _distance(x, y) <= (shorter >= 8 ? 2 : 1);
}

/// The [items] whose name contains [typed] or is close to it, best first.
List<T> similar<T>(
  String typed,
  Iterable<T> items,
  String Function(T item) nameOf,
) {
  final text = comparable(typed);
  if (text.isEmpty) return const [];
  int? rank(T item) {
    final name = comparable(nameOf(item));
    if (name == text) return 0;
    if (name.startsWith(text)) return 1;
    if (name.contains(text)) return 2;
    return isProbablySame(name, text) ? 3 : null;
  }

  return [
    for (var wanted = 0; wanted <= 3; wanted++)
      for (final item in items)
        if (rank(item) == wanted) item,
  ];
}

/// How many letters were added, left out, changed or swapped with the next.
int _distance(String a, String b) {
  var beforePrevious = <int>[];
  var previous = [for (var j = 0; j <= b.length; j++) j];
  for (var i = 1; i <= a.length; i++) {
    final current = [i];
    for (var j = 1; j <= b.length; j++) {
      var best = previous[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1);
      if (previous[j] + 1 < best) best = previous[j] + 1;
      if (current[j - 1] + 1 < best) best = current[j - 1] + 1;
      final isSwapped =
          i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1];
      if (isSwapped && beforePrevious[j - 2] + 1 < best) {
        best = beforePrevious[j - 2] + 1;
      }
      current.add(best);
    }
    beforePrevious = previous;
    previous = current;
  }
  return previous.last;
}
