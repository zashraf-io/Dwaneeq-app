import 'package:drift/drift.dart';

import '../domain/calendar_date.dart';
import '../domain/models.dart';
import '../domain/money.dart';
import '../domain/schedules.dart';
import 'converters.dart';
import 'tables.dart';

part 'database.g.dart';

/// The device's SQLite file. After changing a table, raise [currentVersion],
/// add the migration and save the new schema (see `drift_schemas/README.md`).
@DriftDatabase(
  tables: [
    Profiles,
    Wallets,
    Categories,
    People,
    Entries,
    Shortcuts,
    Schedules,
    ScheduleEvents,
    Wishes,
    ExchangeRates,
    Outbox,
    SyncState,
    Drafts,
  ],
)
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  static const currentVersion = 1;

  @override
  int get schemaVersion => currentVersion;

  /// Every table that is copied to the server.
  late final List<TableInfo<SyncedTable, Object>> syncedTables = [
    profiles,
    wallets,
    categories,
    people,
    entries,
    shortcuts,
    schedules,
    scheduleEvents,
    wishes,
  ];
}
