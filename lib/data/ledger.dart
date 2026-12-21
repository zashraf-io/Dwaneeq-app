import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/texts.dart';

/// Set when the app starts, once the database is open.
final actionsProvider = Provider<Actions>(
  (ref) => throw StateError('The database is not open'),
);

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final profileProvider = StreamProvider<Profile?>(
  (ref) => ref.watch(actionsProvider).read.profile.watch(),
);
final _walletsProvider = StreamProvider<List<Wallet>>(
  (ref) => ref.watch(actionsProvider).read.wallets.watch(),
);
final _categoriesProvider = StreamProvider<List<Category>>(
  (ref) => ref.watch(actionsProvider).read.categories.watch(),
);
final _peopleProvider = StreamProvider<List<Person>>(
  (ref) => ref.watch(actionsProvider).read.people.watch(),
);
final _entriesProvider = StreamProvider<List<Entry>>(
  (ref) => ref.watch(actionsProvider).read.entries().watch(),
);
final _schedulesProvider = StreamProvider<List<Schedule>>(
  (ref) => ref.watch(actionsProvider).read.schedules.watch(),
);
final _eventsProvider = StreamProvider<List<ScheduleEvent>>(
  (ref) => ref.watch(actionsProvider).read.scheduleEvents.watch(),
);

/// Everything the screens show, or null while it is loading.
final ledgerProvider = Provider<Ledger?>((ref) {
  final profile = ref.watch(profileProvider).requireValueOrNull;
  final wallets = ref.watch(_walletsProvider).requireValueOrNull;
  final categories = ref.watch(_categoriesProvider).requireValueOrNull;
  final people = ref.watch(_peopleProvider).requireValueOrNull;
  final entries = ref.watch(_entriesProvider).requireValueOrNull;
  final schedules = ref.watch(_schedulesProvider).requireValueOrNull;
  final events = ref.watch(_eventsProvider).requireValueOrNull;
  if (profile == null ||
      wallets == null ||
      categories == null ||
      people == null ||
      entries == null ||
      schedules == null ||
      events == null) {
    return null;
  }
  // The app's own categories are named in the user's language.
  final texts = lookupTexts(Locale(profile.language));
  return Ledger(
    base: profile.baseCurrency,
    wallets: wallets,
    categories: [
      for (final category in categories)
        category.isBuiltIn
            ? category.withName(_builtInName(texts, category.id))
            : category,
    ],
    people: people,
    entries: entries,
    schedules: schedules,
    events: events,
  );
});

String _builtInName(Texts texts, String id) => switch (id) {
  BuiltInCategory.transferFees => texts.transferFees,
  _ => BuiltInCategory.names[id]!,
};

extension<T> on AsyncValue<T> {
  /// The value, or null while loading. An error is thrown, not hidden.
  T? get requireValueOrNull => hasValue || hasError ? requireValue : null;
}

/// The user's data with the figures that several screens need.
final class Ledger {
  Ledger({
    required this.base,
    required this.wallets,
    required this.categories,
    required this.people,
    required this.entries,
    this.schedules = const [],
    this.events = const [],
  });

  final Currency base;
  final List<Wallet> wallets;
  final List<Category> categories;
  final List<Person> people;

  /// Oldest first.
  final List<Entry> entries;

  final List<Schedule> schedules;
  final List<ScheduleEvent> events;

  late final walletsById = {for (final wallet in wallets) wallet.id: wallet};
  late final peopleById = {for (final person in people) person.id: person};
  late final tree = CategoryTree(categories);
  late final balances = walletBalances(wallets, entries);
  late final debts = personBalances(entries);

  late final costs = calculateCurrencyCosts(
    wallets: wallets,
    entries: entries,
    baseCurrency: base,
  );

  /// The planned dates up to [until] that are not dealt with yet.
  List<PendingItem> waiting({required CalendarDate until}) => pendingItems(
    schedules: schedules,
    events: events,
    entries: entries,
    until: until,
  );

  /// Whether something very similar to [input] was already saved that day.
  bool hasLike(EntryInput input) => entries.reversed.any(
    (entry) =>
        entry.occurredOn == input.occurredOn &&
        entry.kind == input.kind &&
        entry.amount == input.amount &&
        (tree.resolve(entry.categoryId)?.id == input.categoryId ||
            (input.note.isNotEmpty && entry.note == input.note.trim())),
  );

  /// What [personId] owes in each currency, without the entries in [except].
  Map<Currency, Money> debtsOf(
    String? personId, {
    Set<String> except = const {},
  }) =>
      (except.isEmpty
          ? debts
          : personBalances(
              entries.where((entry) => !except.contains(entry.id)),
            ))[personId] ??
      const {};

  /// The place of each top-level expense category in the chart colours. It
  /// follows spending over all time, so a category has one colour everywhere.
  late final categoryPlaces = _places(
    spendingByCategory(entries, tree, base, topLevelOnly: true),
  );

  /// The same for income categories.
  late final incomePlaces = _places(
    incomeByCategory(entries, tree, base, topLevelOnly: true),
  );

  static Map<String, int> _places(Map<String?, Money> amounts) {
    final sorted =
        amounts.entries.where((amount) => amount.key != null).toList()
          ..sort((a, b) {
            final bySize = b.value.compareTo(a.value);
            return bySize != 0 ? bySize : a.key!.compareTo(b.key!);
          });
    return {for (final (place, amount) in sorted.indexed) amount.key!: place};
  }

  List<Wallet> get activeWallets => [
    for (final wallet in wallets)
      if (!wallet.isArchived) wallet,
  ];

  /// How often each category and person was used in the latest entries.
  late final _uses = () {
    final uses = <String, int>{};
    void count(String? id) {
      if (id != null) uses[id] = (uses[id] ?? 0) + 1;
    }

    for (final entry in entries.reversed.take(500)) {
      final category = tree.resolve(entry.categoryId);
      count(category?.id);
      count(category?.parentId);
      count(entry.personId);
    }
    return uses;
  }();

  List<T> _mostUsedFirst<T>(Iterable<T> items, String Function(T item) idOf) {
    final indexed = items.indexed.toList()
      ..sort((a, b) {
        final byUse = (_uses[idOf(b.$2)] ?? 0).compareTo(
          _uses[idOf(a.$2)] ?? 0,
        );
        return byUse != 0 ? byUse : a.$1.compareTo(b.$1);
      });
    return [for (final (_, item) in indexed) item];
  }

  /// The categories to choose from under [parentId], or at the top if null.
  /// The app's own are for finding entries, not for choosing: they are only
  /// listed if [withBuiltIn].
  List<Category> categoriesFor(
    CategoryType type, {
    String? parentId,
    bool withBuiltIn = false,
  }) => _mostUsedFirst(
    categories.where(
      (category) =>
          !category.isArchived &&
          (withBuiltIn || !category.isBuiltIn) &&
          category.type == type &&
          category.parentId == parentId,
    ),
    (category) => category.id,
  );

  late final activePeople = _mostUsedFirst(
    people.where((person) => !person.isArchived),
    (person) => person.id,
  );

  /// The category's name, after its parent's if it has one.
  String? categoryName(String? id) {
    final category = tree.resolve(id);
    if (category == null) return null;
    final parent = tree.resolve(category.parentId);
    return parent == null ? category.name : '${parent.name} › ${category.name}';
  }
}
