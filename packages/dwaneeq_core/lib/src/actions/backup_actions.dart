import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../data/backup_file.dart';
import '../data/changes.dart';
import '../data/database.dart';
import '../data/reader.dart';
import '../data/tables.dart';
import '../domain/models.dart';
import '../domain/money.dart';
import '../domain/validation.dart';
import 'context.dart';
import 'problems.dart';

enum ImportProblem {
  /// A value is missing, unknown or of the wrong type.
  unreadable,
  repeatedId,

  /// It points to something that is in neither the file nor the app.
  missingReference,

  /// The app would have refused it.
  breaksRules,
}

typedef InvalidRow = ({String table, Object? id, ImportProblem problem});

/// What an import would do.
final class ImportPreview {
  const ImportPreview({
    required this.newRows,
    required this.alreadyPresent,
    required this.invalid,
  });

  /// How many rows would be added, by table name. Deleted rows are included.
  final Map<String, int> newRows;

  /// Rows that stay as they are in the app.
  final int alreadyPresent;

  /// If there are any, nothing can be imported.
  final List<InvalidRow> invalid;

  int get newCount => newRows.values.fold(0, (sum, count) => sum + count);
}

/// The file has rows that cannot be imported. Nothing was saved.
final class ImportRefused implements Exception {
  const ImportRefused(this.invalid);

  final List<InvalidRow> invalid;

  @override
  String toString() =>
      'ImportRefused: ${invalid.length} rows, first: ${invalid.first}';
}

final class BackupActions {
  const BackupActions(this._context);

  final ActionContext _context;
  LocalDatabase get _db => _context.database;

  /// Everything the user has, as text for a file. It is not encrypted.
  Future<String> export() async {
    final profile = await _context.read.profile.get();
    if (profile == null) throw const ActionRefused(ActionProblem.notSetUp);
    final file = await BackupFile.read(
      _db,
      accountId: profile.id,
      baseCurrency: profile.baseCurrency,
    );
    return file.encode();
  }

  /// Checks a file without saving anything.
  Future<ImportPreview> preview(String text) async =>
      (await _plan(BackupFile.decode(text))).preview;

  /// Adds what is in the file and not in the app. Saves everything or nothing.
  Future<ImportPreview> import(String text) {
    final file = BackupFile.decode(text);
    return _context.change((change) async {
      final plan = await _plan(file);
      if (plan.preview.invalid.isNotEmpty) {
        throw ImportRefused(plan.preview.invalid);
      }
      for (final (table, row) in plan.rows) {
        await change.insertValues(table, row);
      }
      return plan.preview;
    });
  }

  Future<_Plan> _plan(BackupFile file) async {
    final profile = await _context.read.profile.get();
    final isSameAccount = profile == null || profile.id == file.accountId;
    if (profile == null && (file.tables['profiles'] ?? const []).isEmpty) {
      throw const ActionRefused(ActionProblem.notSetUp);
    }
    if (profile != null && profile.baseCurrency != file.baseCurrency) {
      throw const ActionRefused(ActionProblem.baseCurrencyFixed);
    }

    final tables = {
      for (final table in _db.syncedTables) table.actualTableName: table,
    };
    if (!tables.keys.toSet().containsAll(file.tables.keys)) {
      throw const BackupUnreadable(BackupFault.notABackup);
    }

    final renamer = isSameAccount ? null : _Renamer(profile.id, file);
    final invalid = <InvalidRow>[];
    final rows = <(TableInfo<SyncedTable, Object>, _Row)>[];
    final newRows = <String, int>{};
    final ids = <String, Set<String>>{};
    var alreadyPresent = 0;
    for (final MapEntry(key: name, value: table) in tables.entries) {
      final stored = await _db.customSelect('SELECT id FROM $name').get();
      final storedIds = {for (final row in stored) row.read<String>('id')};
      final known = ids[name] = {...storedIds};
      // Another account keeps its own settings.
      if (name == 'profiles' && !isSameAccount) continue;
      final seen = <String>{};
      for (final original in file.tables[name] ?? const <_Row>[]) {
        void refuse(ImportProblem problem) =>
            invalid.add((table: name, id: original['id'], problem: problem));
        if (!_isReadable(table, original)) {
          refuse(ImportProblem.unreadable);
          continue;
        }
        final row = renamer?.rename(name, original) ?? original;
        final id = row['id']! as String;
        if (!seen.add(id)) {
          refuse(ImportProblem.repeatedId);
        } else if (storedIds.contains(id)) {
          alreadyPresent++;
        } else {
          known.add(id);
          rows.add((table, row));
          newRows[name] = (newRows[name] ?? 0) + 1;
        }
      }
    }

    final rules = await _Rules.read(_context, file.baseCurrency, rows);
    for (final (table, row) in rows) {
      final name = table.actualTableName;
      final references = _references[name] ?? const {};
      final isComplete = references.entries.every(
        (reference) =>
            row[reference.key] == null ||
            ids[reference.value]!.contains(row[reference.key]),
      );
      final problem = !isComplete
          ? ImportProblem.missingReference
          : !rules.allow(table, row)
          ? ImportProblem.breaksRules
          : null;
      if (problem != null) {
        invalid.add((table: name, id: row['id'], problem: problem));
      }
    }
    return _Plan(
      rows,
      ImportPreview(
        newRows: newRows,
        alreadyPresent: alreadyPresent,
        invalid: invalid,
      ),
    );
  }
}

typedef _Row = Map<String, Object?>;

final class _Plan {
  const _Plan(this.rows, this.preview);

  final List<(TableInfo<SyncedTable, Object>, _Row)> rows;
  final ImportPreview preview;
}

/// The columns that hold the id of a row in another table.
const _references = {
  'categories': {'parent_id': 'categories', 'merged_into_id': 'categories'},
  'entries': {
    'wallet_id': 'wallets',
    'to_wallet_id': 'wallets',
    'category_id': 'categories',
    'person_id': 'people',
    'refund_of_id': 'entries',
    'schedule_event_id': 'schedule_events',
  },
  'shortcuts': {
    'wallet_id': 'wallets',
    'category_id': 'categories',
    'person_id': 'people',
  },
  'schedules': {
    'wallet_id': 'wallets',
    'to_wallet_id': 'wallets',
    'category_id': 'categories',
    'person_id': 'people',
  },
  'schedule_events': {'schedule_id': 'schedules', 'entry_id': 'entries'},
};

/// Whether [row] has exactly the table's columns, each written the way the app
/// writes it.
bool _isReadable(TableInfo<Table, Object?> table, Map<String, Object?> row) {
  final columns = [
    for (final column in table.$columns)
      if (!BackupFile.serverColumns.contains(column.name)) column,
  ];
  if (row.length != columns.length) return false;
  for (final column in columns) {
    if (!row.containsKey(column.name)) return false;
    final value = row[column.name];
    if (value == null) {
      if (!column.$nullable) return false;
      continue;
    }
    final isRightType = switch (column.type) {
      DriftSqlType.string => value is String,
      DriftSqlType.int => value is int,
      DriftSqlType.bool => value is bool,
      _ => false,
    };
    if (!isRightType) return false;
    final isId = column.name == 'id' || column.name.endsWith('_id');
    if (isId && !Uuid.isValidUUID(fromString: value as String)) return false;
    if (column is GeneratedColumnWithTypeConverter) {
      try {
        final converter = column.converter as TypeConverter<Object?, Object?>;
        if (converter.toSql(converter.fromSql(value)) != value) return false;
      } catch (_) {
        return false;
      }
    }
  }
  return true;
}

/// Gives rows ids that belong to another account. The same file always gives
/// the same ids, so importing it again adds nothing.
final class _Renamer {
  _Renamer(this._accountId, BackupFile file) {
    // These ids must stay the ones that the app calculates for a date.
    for (final row in file.tables['schedule_events'] ?? const <_Row>[]) {
      if (row case {
        'id': final String id,
        'schedule_id': final String scheduleId,
        'due_on': final String dueOn,
      }) {
        _eventIds[id] = eventIdOf(_idOf(scheduleId), dueOn);
      }
    }
  }

  final String _accountId;
  final _eventIds = <String, String>{};

  String _idOf(String id) => _eventIds[id] ?? derivedId(_accountId, id);

  _Row rename(String table, _Row row) => {
    for (final MapEntry(:key, :value) in row.entries)
      key: value != null && (key == 'id' || key.endsWith('_id'))
          ? _idOf(value as String)
          : value,
    // The account already has a default wallet.
    if (table == 'wallets') 'is_default': false,
  };
}

/// Checks imported rows with the same rules as new ones.
final class _Rules {
  const _Rules(this._context, this._base, this._wallets, this._categories);

  static Future<_Rules> read(
    ActionContext context,
    Currency base,
    List<(TableInfo<SyncedTable, Object>, _Row)> rows,
  ) async {
    final db = context.database;
    Iterable<D> added<D>(TableInfo<SyncedTable, D> table) => rows
        .where((item) => item.$1 == table)
        .map((item) => _typed(table, item.$2));
    // Entries can belong to a wallet or category that was deleted elsewhere.
    final wallets = walletsOf([
      ...await db.select(db.wallets).get(),
      ...added(db.wallets),
    ]);
    final categories = categoriesOf([
      ...await db.select(db.categories).get(),
      ...added(db.categories),
    ]);
    return _Rules(
      context,
      base,
      {for (final wallet in wallets) wallet.id: wallet},
      {for (final category in categories) category.id: category},
    );
  }

  final ActionContext _context;
  final Currency _base;
  final Map<String, Wallet> _wallets;
  final Map<String, Category> _categories;

  bool allow(TableInfo<SyncedTable, Object> table, Map<String, Object?> row) {
    final db = _context.database;
    try {
      if (table == db.entries) {
        // Deleted entries too, because they can be restored.
        return validateEntry(
          entryOf(_typed(db.entries, row)),
          wallets: _wallets,
          categories: _categories,
          baseCurrency: _base,
          today: _context.today,
        ).isEmpty;
      }
      if (table == db.wallets) {
        final wallet = _wallets[row['id']]!;
        return wallet.currency == _base ||
            wallet.opening.isZero ||
            wallet.openingRate != null;
      }
      // Building these fails if their values do not fit together.
      if (table == db.schedules) scheduleOf(_typed(db.schedules, row));
      if (table == db.scheduleEvents) {
        scheduleEventOf(_typed(db.scheduleEvents, row));
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}

D _typed<D>(TableInfo<SyncedTable, D> table, Map<String, Object?> row) =>
    table.map({
          for (final MapEntry(:key, :value) in row.entries)
            key: value is bool ? (value ? 1 : 0) : value,
        })
        as D;
