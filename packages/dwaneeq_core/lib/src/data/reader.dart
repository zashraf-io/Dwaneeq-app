import 'package:drift/drift.dart';

import '../domain/calendar_date.dart';
import '../domain/models.dart';
import '../domain/money.dart';
import '../domain/repeats.dart';
import '../domain/schedules.dart';
import 'database.dart';
import 'tables.dart';

/// Something that can be read once or followed as it changes.
final class Query<T> {
  const Query._(this.get, this.watch);

  final Future<T> Function() get;
  final Stream<T> Function() watch;

  static Query<T> _of<R, T>(
    Selectable<R> rows,
    T Function(List<R> rows) read,
  ) =>
      Query._(() async => read(await rows.get()), () => rows.watch().map(read));
}

typedef LatestRates = ({CalendarDate date, Map<Currency, Rate> perUsd});

/// Reads the user's data. Deleted rows are never returned.
final class Reader {
  const Reader(this._database);

  final LocalDatabase _database;

  SimpleSelectStatement<T, D> _live<T extends SyncedTable, D>(
    TableInfo<T, D> table,
  ) => _database.select(table)..where((row) => row.deletedAt.isNull());

  /// Null until the first setup.
  Query<Profile?> get profile => Query._of(
    // The oldest wins if two devices were set up before they synced.
    _live(_database.profiles)..orderBy([
      (row) => OrderingTerm(expression: row.createdAt),
      (row) => OrderingTerm(expression: row.id),
    ]),
    (rows) => rows.isEmpty ? null : _profileOf(rows.first),
  );

  /// In the user's order, with exactly one default.
  Query<List<Wallet>> get wallets => Query._of(
    _live(_database.wallets)..orderBy([
      (row) => OrderingTerm(expression: row.sortOrder),
      (row) => OrderingTerm(expression: row.createdAt),
      (row) => OrderingTerm(expression: row.id),
    ]),
    walletsOf,
  );

  Query<List<Category>> get categories => Query._of(
    _live(_database.categories)
      ..orderBy([(row) => OrderingTerm(expression: row.name)]),
    categoriesOf,
  );

  Query<List<Person>> get people => Query._of(
    _live(_database.people)
      ..orderBy([(row) => OrderingTerm(expression: row.name)]),
    (rows) => [
      for (final row in rows)
        Person(
          id: row.id,
          name: row.name,
          aliases: row.aliases,
          isArchived: row.archivedAt != null,
        ),
    ],
  );

  /// Oldest first. Both limits are included, and either can be left out.
  Query<List<Entry>> entries({CalendarDate? from, CalendarDate? to}) {
    final rows = _live(_database.entries);
    if (from != null) {
      rows.where((row) => row.occurredOn.isBiggerOrEqualValue('$from'));
    }
    if (to != null) {
      rows.where((row) => row.occurredOn.isSmallerOrEqualValue('$to'));
    }
    rows.orderBy([
      (row) => OrderingTerm(expression: row.occurredOn),
      (row) => OrderingTerm(expression: row.createdAt),
      (row) => OrderingTerm(expression: row.id),
    ]);
    return Query._of(rows, (rows) => rows.map(entryOf).toList());
  }

  /// The newest saved exchange rates, as units per US dollar. Null if there
  /// are none.
  Query<LatestRates?> get latestRates => Query._of(
    _database.select(_database.exchangeRates)
      ..orderBy([
        (row) => OrderingTerm(expression: row.rateOn, mode: OrderingMode.desc),
      ])
      ..limit(Currency.all.length),
    (rows) => rows.isEmpty
        ? null
        : (
            date: rows.first.rateOn,
            perUsd: {
              for (final row in rows)
                if (row.rateOn == rows.first.rateOn) row.currency: row.perUsd,
            },
          ),
  );

  Query<List<Shortcut>> get shortcuts => Query._of(
    _live(_database.shortcuts)
      ..orderBy([(row) => OrderingTerm(expression: row.createdAt)]),
    (rows) => [
      for (final row in rows)
        if (row.amountMinor case final amount?)
          Shortcut(
            id: row.id,
            label: row.label,
            kind: row.kind,
            amount: Money(amount, row.currency),
            walletId: row.walletId,
            categoryId: row.categoryId,
            personId: row.personId,
            isPinned: row.isPinned,
          ),
    ],
  );

  /// Oldest first.
  Query<List<Wish>> get wishes => Query._of(
    _live(_database.wishes)
      ..orderBy([(row) => OrderingTerm(expression: row.createdAt)]),
    (rows) => [
      for (final row in rows)
        Wish(
          id: row.id,
          name: row.name,
          price: Money(row.priceMinor, row.currency),
          isDone: row.doneAt != null,
        ),
    ],
  );

  Query<List<Schedule>> get schedules => Query._of(
    _live(_database.schedules)
      ..orderBy([(row) => OrderingTerm(expression: row.createdAt)]),
    (rows) => rows.map(scheduleOf).toList(),
  );

  Query<List<ScheduleEvent>> get scheduleEvents => Query._of(
    _live(_database.scheduleEvents)
      ..orderBy([(row) => OrderingTerm(expression: row.dueOn)]),
    (rows) => rows.map(scheduleEventOf).toList(),
  );
}

Profile _profileOf(ProfileRow row) => Profile(
  id: row.id,
  baseCurrency: row.baseCurrency,
  language: row.language,
  reminderTime: row.reminderTime,
  headsUpOn: row.headsUpOn,
);

List<Wallet> walletsOf(List<WalletRow> rows) {
  // Two devices can each choose a default before they sync. The latest wins,
  // and a choice that was never synced is the latest.
  final candidates = rows.where((row) => row.isDefault).toList()
    ..sort((a, b) {
      final (x, y) = (a.updatedAt, b.updatedAt);
      if (x == y) return a.id.compareTo(b.id);
      return x == null ? -1 : (y == null ? 1 : y.compareTo(x));
    });
  final defaultId = (candidates.isEmpty ? rows : candidates).firstOrNull?.id;
  return [
    for (final row in rows)
      Wallet(
        id: row.id,
        name: row.name,
        type: row.type,
        opening: Money(row.openingMinor, row.currency),
        openingDate: row.openingDate,
        openingRate: row.openingRate,
        isDefault: row.id == defaultId,
        isArchived: row.archivedAt != null,
      ),
  ];
}

List<Category> categoriesOf(List<CategoryRow> rows) => [
  for (final row in rows)
    Category(
      id: row.id,
      name: row.name,
      type: row.type,
      parentId: row.parentId,
      mergedIntoId: row.mergedIntoId,
      isArchived: row.archivedAt != null,
    ),
];

Schedule scheduleOf(ScheduleRow row) => Schedule(
  id: row.id,
  name: row.name,
  kind: row.kind,
  amount: Money(row.amountMinor, row.currency),
  amountMode: row.amountMode,
  startOn: row.startOn,
  every: row.everyN,
  unit: row.unit,
  endOn: row.endOn,
  walletId: row.walletId,
  toWalletId: row.toWalletId,
  categoryId: row.categoryId,
  personId: row.personId,
  autoSave: row.autoSave,
);

ScheduleEvent scheduleEventOf(ScheduleEventRow row) => ScheduleEvent(
  id: row.id,
  scheduleId: row.scheduleId,
  dueOn: row.dueOn,
  status: row.status,
  postponedTo: row.postponedTo,
  entryId: row.entryId,
);

Entry entryOf(EntryRow row) => Entry(
  id: row.id,
  kind: row.kind,
  occurredOn: row.occurredOn,
  createdAt: row.createdAt,
  amount: Money(row.amountMinor, row.currency),
  walletId: row.walletId,
  toWalletId: row.toWalletId,
  toAmount: row.toAmountMinor == null
      ? null
      : Money(row.toAmountMinor!, row.toCurrency!),
  categoryId: row.categoryId,
  personId: row.personId,
  rate: row.rate,
  rateSource: row.rateSource,
  base: row.baseMinor == null ? null : Money(row.baseMinor!, row.baseCurrency!),
  note: row.note,
  rawText: row.rawText,
  groupId: row.groupId,
  refundOfId: row.refundOfId,
  scheduleEventId: row.scheduleEventId,
  source: row.source,
);

EntriesCompanion rowOfEntry(Entry entry) => EntriesCompanion.insert(
  id: entry.id,
  createdAt: entry.createdAt,
  kind: entry.kind,
  occurredOn: entry.occurredOn,
  walletId: Value(entry.walletId),
  currency: entry.amount.currency,
  amountMinor: entry.amount.minor,
  toWalletId: Value(entry.toWalletId),
  toCurrency: Value(entry.toAmount?.currency),
  toAmountMinor: Value(entry.toAmount?.minor),
  categoryId: Value(entry.categoryId),
  personId: Value(entry.personId),
  rate: Value(entry.rate),
  rateSource: Value(entry.rateSource),
  baseMinor: Value(entry.base?.minor),
  baseCurrency: Value(entry.base?.currency),
  note: Value(entry.note),
  rawText: Value(entry.rawText),
  groupId: Value(entry.groupId),
  refundOfId: Value(entry.refundOfId),
  scheduleEventId: Value(entry.scheduleEventId),
  source: entry.source,
);
