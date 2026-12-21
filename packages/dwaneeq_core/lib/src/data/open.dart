import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import 'database.dart';

/// The file was written by a newer version of the app.
final class DatabaseTooNew implements Exception {
  const DatabaseTooNew(this.version);

  final int version;

  @override
  String toString() => 'The database has newer structure $version';
}

/// The file has an older structure, and [openLocalDatabase] was told not to
/// upgrade it.
final class DatabaseNeedsUpgrade implements Exception {
  const DatabaseNeedsUpgrade();

  @override
  String toString() => 'The database must be upgraded by the app first';
}

/// Opens the database at [path], creating or upgrading it if needed.
///
/// Before an upgrade the file is copied. If the upgrade fails, or the app is
/// closed during it, the copy is put back. A background job that must not
/// change the file's structure passes `canUpgrade: false`.
Future<LocalDatabase> openLocalDatabase(
  String path, {
  bool canUpgrade = true,
}) => openWithCopy(
  path,
  version: LocalDatabase.currentVersion,
  create: LocalDatabase.new,
  canUpgrade: canUpgrade,
);

Future<T> openWithCopy<T extends GeneratedDatabase>(
  String path, {
  required int version,
  required T Function(QueryExecutor executor) create,
  bool canUpgrade = true,
}) async {
  if (!canUpgrade) {
    final file = File(path);
    if (!file.existsSync() || File('$path.before-upgrade').existsSync()) {
      throw const DatabaseNeedsUpgrade();
    }
    if (_versionOf(path) != version) throw const DatabaseNeedsUpgrade();
  }
  final file = File(path);
  final copy = File('$path.before-upgrade');
  // A copy that is still here means the last upgrade did not finish.
  if (copy.existsSync()) _putBack(copy, path);

  final oldVersion = file.existsSync() ? _versionOf(path) : 0;
  if (oldVersion > version) throw DatabaseTooNew(oldVersion);
  final isUpgrade = oldVersion > 0 && oldVersion < version;
  if (isUpgrade) _copy(path, copy);

  final database = create(
    NativeDatabase.createInBackground(
      file,
      setup: (raw) => raw
        ..execute('PRAGMA busy_timeout = 5000')
        ..execute('PRAGMA journal_mode = WAL'),
    ),
  );
  try {
    // Drift opens the file, and upgrades it, at the first query.
    await database.customSelect('SELECT 1').get();
  } catch (_) {
    await database.close();
    if (isUpgrade) _putBack(copy, path);
    rethrow;
  }
  if (isUpgrade) copy.deleteSync();
  return database;
}

int _versionOf(String path) {
  final raw = sqlite3.open(path);
  try {
    return raw.userVersion;
  } finally {
    raw.dispose();
  }
}

void _copy(String path, File copy) {
  // The final name appears only once the copy is complete.
  final unfinished = File('${copy.path}.tmp');
  if (unfinished.existsSync()) unfinished.deleteSync();
  final raw = sqlite3.open(path);
  try {
    raw.execute('VACUUM INTO ?', [unfinished.path]);
  } finally {
    raw.dispose();
  }
  unfinished.renameSync(copy.path);
}

void _putBack(File copy, String path) {
  for (final suffix in ['-wal', '-shm']) {
    final leftover = File('$path$suffix');
    if (leftover.existsSync()) leftover.deleteSync();
  }
  copy.renameSync(path);
}
