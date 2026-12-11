import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';

import '../actions/rate_actions.dart';
import '../data/converters.dart';
import '../data/database.dart';
import '../domain/calendar_date.dart';
import '../domain/money.dart';
import 'server.dart';

/// What the server knows about the signed-in user.
typedef Account = ({
  String userId,
  String email,
  bool isOwner,

  /// Null if the account has no data yet.
  String? baseCurrency,
});

typedef Member = ({String email, bool active, bool isOwner, bool hasJoined});

/// A change that the server did not accept.
typedef RefusedChange = ({DateTime savedAt, String reason, int rowCount});

typedef SyncStatus = ({
  /// Changes that the server does not have yet, without the refused ones.
  int waiting,
  List<RefusedChange> refused,
  DateTime? lastSyncAt,
});

/// The server's functions, with their values.
final class ServerFunctions {
  const ServerFunctions(this._server);

  /// Raise this when an app must not sync with the server's older data any
  /// more. The server then refuses apps below its `oldest_sync_version`.
  static const syncVersion = 1;

  final SyncServer _server;

  Future<Map<String, dynamic>> _map(
    String function,
    Map<String, Object?> arguments,
  ) async => await _call(function, arguments) as Map<String, dynamic>;

  Future<Object?> _call(String function, Map<String, Object?> arguments) =>
      _server.call(function, {...arguments, 'sync_version': syncVersion});

  Future<Account> account() async {
    final answer = await _map('my_account', const {});
    return (
      userId: answer['user_id'] as String,
      email: answer['email'] as String,
      isOwner: answer['is_owner'] as bool,
      baseCurrency: answer['base_currency'] as String?,
    );
  }

  /// Only for the owner.
  Future<List<Member>> members() async => [
    for (final member in await _call('list_members', const {}) as List<dynamic>)
      (
        email: member['email'] as String,
        active: member['active'] as bool,
        isOwner: member['is_owner'] as bool,
        hasJoined: member['has_joined'] as bool,
      ),
  ];

  /// Invites [email], or takes its access away. Only for the owner.
  Future<void> setMember(String email, {required bool isActive}) =>
      _call('set_member', {'member_email': email, 'is_active': isActive});

  /// Deletes the user and all their data from the server, for ever.
  Future<void> deleteMyAccount() => _server.call('delete_my_account', const {});

  /// The market rates of [days] that the server has, with every currency.
  /// A day that the server misses, or has only in part, is left out.
  Future<Map<CalendarDate, List<MarketRate>>> marketRates(
    Iterable<CalendarDate> days,
  ) async {
    final asked = {...days};
    if (asked.isEmpty) return const {};
    final answer = await _call('market_rates', {
      'days': [for (final day in asked) '$day'],
    });
    final found = <CalendarDate, Map<Currency, MarketRate>>{};
    for (final row in answer! as List<dynamic>) {
      final day = CalendarDate.parse(row['rate_on'] as String);
      final Currency currency;
      try {
        currency = Currency.of(row['currency'] as String);
      } on ArgumentError {
        continue; // A currency this version does not know.
      }
      (found[day] ??= {})[currency] = MarketRate(
        day,
        currency,
        Rate.parse(row['per_usd'] as String),
      );
    }
    final needed = Currency.all.where((c) => c != Currency.usd).length;
    return {
      for (final MapEntry(key: day, value: rates) in found.entries)
        if (asked.contains(day) && rates.length == needed)
          day: rates.values.toList(),
    };
  }
}

/// Copies changes between this device and the server.
final class SyncEngine {
  SyncEngine(
    this._db,
    SyncServer server, {
    DateTime Function() now = DateTime.now,
  }) : _functions = ServerFunctions(server),
       _now = now;

  /// About how many rows are sent at once. A single change is never split.
  static const _pushRows = 400;
  static const _pageSize = 500;

  final LocalDatabase _db;
  final ServerFunctions _functions;
  final DateTime Function() _now;

  Future<void>? _running;

  /// Sends what is waiting, then fetches what is new. If it is already
  /// running, this is the same run. Throws [ServerException].
  Future<void> run() => _running ??= () async {
    try {
      await _push();
      await _pull();
    } on TypeError catch (error) {
      throw ServerException(ServerProblem.broken, '$error');
    } finally {
      _running = null;
    }
  }();

  /// Waits for the current run, whatever its result is. Needed before the
  /// database is closed.
  Future<void> finish() async {
    try {
      await _running;
    } on ServerException {
      // Whoever started it was told.
    }
  }

  Future<void> _push() async {
    // Changes saved during this run are included, if they come in time.
    for (var lastSeq = 0; ;) {
      final items = <OutboxRow>[];
      final rows = <List<dynamic>>[];
      final waiting =
          await (_db.select(_db.outbox)
                ..where((o) => o.seq.isBiggerThanValue(lastSeq))
                ..where((o) => o.error.isNull())
                ..orderBy([(o) => OrderingTerm.asc(o.seq)])
                ..limit(_pushRows))
              .get();
      var count = 0;
      for (final item in waiting) {
        final changed = jsonDecode(item.payload) as List<dynamic>;
        if (items.isNotEmpty && count + changed.length > _pushRows) break;
        items.add(item);
        rows.add(changed);
        count += changed.length;
      }
      if (items.isEmpty) return;
      lastSeq = items.last.seq;

      final answer = await _functions._map('push_changes', {
        'changes': [
          for (final (index, item) in items.indexed)
            {'change_id': item.changeId, 'rows': rows[index]},
        ],
      });
      final refused = answer['refused'] as Map<String, dynamic>;
      await _db.transaction(() async {
        for (final item in items) {
          final row = _db.outbox.seq.equals(item.seq);
          if (refused[item.changeId] case final String reason) {
            await (_db.update(
              _db.outbox,
            )..where((_) => row)).write(OutboxCompanion(error: Value(reason)));
          } else {
            await (_db.delete(_db.outbox)..where((_) => row)).go();
          }
        }
        await _store(answer['rows'] as List<dynamic>);
      });
    }
  }

  Future<void> _pull() async {
    for (var isMore = true; isMore;) {
      final answer = await _functions._map('pull_changes', {
        'after': await _position(),
        'page_size': _pageSize,
      });
      isMore = answer['more'] as bool;
      final last = answer['last'] as int;
      await _db.transaction(() async {
        await _store(answer['rows'] as List<dynamic>);
        await _db
            .into(_db.syncState)
            .insertOnConflictUpdate(
              SyncStateCompanion(
                id: const Value(1),
                lastServerSeq: Value(last),
                lastSyncAt: isMore ? const Value.absent() : Value(_now()),
              ),
            );
      });
    }
  }

  Future<int> _position() async =>
      (await _db.select(_db.syncState).getSingleOrNull())?.lastServerSeq ?? 0;

  /// Writes rows from the server. A row that was changed here and not sent yet
  /// stays as it is: the server returns it again after that change.
  Future<void> _store(List<dynamic> rows) async {
    if (rows.isEmpty) return;
    final changedHere = await _changedHere();
    final tables = {
      for (final table in _db.syncedTables) table.actualTableName: table,
    };
    final stored = <TableInfo<Table, Object?>>{};
    for (final item in rows.cast<Map<String, dynamic>>()) {
      // A newer app may have added tables and columns.
      final table = tables[item['table']];
      if (table == null) continue;
      final row = item['row'] as Map<String, dynamic>;
      if (changedHere.contains((item['table'], row['id']))) continue;
      final columns = [
        for (final column in table.$columns)
          if (row.containsKey(column.name)) column.name,
      ];
      await _db.customStatement(
        'INSERT INTO ${table.actualTableName} (${columns.join(', ')}) '
        'VALUES (${List.filled(columns.length, '?').join(', ')}) '
        'ON CONFLICT (id) DO UPDATE SET '
        '${columns.map((name) => '$name = excluded.$name').join(', ')} '
        'WHERE server_seq IS NULL OR server_seq < excluded.server_seq',
        [
          for (final name in columns)
            switch (row[name]) {
              final bool value => value ? 1 : 0,
              final value => value,
            },
        ],
      );
      stored.add(table);
    }
    _db.markTablesUpdated(stored);
  }

  Future<Set<(String, String)>> _changedHere() async {
    final found = await _db
        .customSelect(
          "SELECT DISTINCT item.value ->> 'table' AS name, "
          "item.value ->> 'id' AS id "
          'FROM outbox, json_each(outbox.payload) AS item',
        )
        .get();
    return {
      for (final row in found)
        (row.read<String>('name'), row.read<String>('id')),
    };
  }

  /// Sends refused changes again at the next run.
  Future<void> retryRefused() =>
      _db.update(_db.outbox).write(const OutboxCompanion(error: Value(null)));

  /// Gives up the refused changes. The next run fetches everything again, so
  /// this device then has what the server has.
  Future<void> dropRefused() => _db.transaction(() async {
    final refused = await (_db.select(
      _db.outbox,
    )..where((o) => o.error.isNotNull())).get();
    await (_db.delete(_db.outbox)..where((o) => o.error.isNotNull())).go();
    final changedHere = await _changedHere();
    for (final item in refused) {
      for (final change in jsonDecode(item.payload) as List<dynamic>) {
        final name = change['table'] as String;
        final id = change['id'] as String;
        if (changedHere.contains((name, id))) continue;
        // Forgets the row's version, so that the server's is taken.
        await _db.customStatement(
          'DELETE FROM $name WHERE id = ? AND server_seq IS NULL',
          [id],
        );
        await _db.customStatement(
          'UPDATE $name SET server_seq = 0 WHERE id = ?',
          [id],
        );
      }
    }
    await _db
        .update(_db.syncState)
        .write(const SyncStateCompanion(lastServerSeq: Value(0)));
    _db.markTablesUpdated(_db.syncedTables);
  });

  static Stream<SyncStatus> watch(LocalDatabase db) => db
      .customSelect('SELECT 1', readsFrom: {db.outbox, db.syncState})
      .watch()
      .asyncMap((_) => status(db));

  static Future<SyncStatus> status(LocalDatabase db) async {
    final found = await db
        .customSelect(
          'SELECT count(*) AS waiting, '
          '(SELECT last_sync_at FROM sync_state) AS last '
          'FROM outbox WHERE error IS NULL',
        )
        .getSingle();
    final refused =
        await (db.select(db.outbox)
              ..where((o) => o.error.isNotNull())
              ..orderBy([(o) => OrderingTerm.asc(o.seq)]))
            .get();
    final last = found.readNullable<String>('last');
    return (
      waiting: found.read<int>('waiting'),
      refused: [
        for (final item in refused)
          (
            savedAt: item.createdAt,
            reason: item.error!,
            rowCount: (jsonDecode(item.payload) as List<dynamic>).length,
          ),
      ],
      lastSyncAt: last == null ? null : const TimeText().fromSql(last),
    );
  }
}
