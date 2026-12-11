import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:dwaneeq_core/src/data/converters.dart';
import 'package:dwaneeq_core/src/data/open.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'generated/schema.dart';
import 'helpers.dart';

void main() {
  late Directory folder;
  late String path;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('dwaneeq_test');
    path = '${folder.path}/data.db';
  });
  tearDown(() => folder.deleteSync(recursive: true));

  test('the tables match the saved structure of the current version', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final connection = await verifier.startAt(LocalDatabase.currentVersion);
    final database = LocalDatabase(connection);
    await verifier.migrateAndValidate(database, LocalDatabase.currentVersion);
    await database.close();
  });

  test('data is still there after closing and opening the file', () async {
    var database = await openLocalDatabase(path);
    await startWithCash(Actions(database));
    await database.close();

    database = await openLocalDatabase(path);
    expect((await Actions(database).read.wallets.get()).single.name, 'Cash');
    await database.close();
  });

  group('upgrading', () {
    void writeVersion1() => sqlite3.open(path)
      ..execute('CREATE TABLE notes (text TEXT)')
      ..execute("INSERT INTO notes VALUES ('kept')")
      ..userVersion = 1
      ..dispose();

    (String, int, String) content() {
      final raw = sqlite3.open(path);
      try {
        return (
          raw.select('SELECT text FROM notes').single['text'] as String,
          raw.userVersion,
          [
            for (final row in raw.select('PRAGMA table_info(notes)'))
              row['name'] as String,
          ].join(' '),
        );
      } finally {
        raw.dispose();
      }
    }

    test('keeps the data and removes the copy', () async {
      writeVersion1();
      final database = await openWithCopy(
        path,
        version: 2,
        create: (executor) => _Version2(executor, fails: false),
      );
      await database.close();
      expect(content(), ('kept', 2, 'text extra'));
      expect(File('$path.before-upgrade').existsSync(), isFalse);
    });

    test('puts the old file back if it fails halfway', () async {
      writeVersion1();
      await expectLater(
        openWithCopy(
          path,
          version: 2,
          create: (executor) => _Version2(executor, fails: true),
        ),
        throwsA(anything),
      );
      expect(content(), ('kept', 1, 'text'));
      expect(File('$path.before-upgrade').existsSync(), isFalse);
    });

    test('starts again if the app was closed during it', () async {
      writeVersion1();
      File(path).copySync('$path.before-upgrade');
      sqlite3.open(path)
        ..execute('ALTER TABLE notes ADD COLUMN extra TEXT')
        ..dispose();
      final database = await openWithCopy(
        path,
        version: 2,
        create: (executor) => _Version2(executor, fails: false),
      );
      await database.close();
      expect(content(), ('kept', 2, 'text extra'));
    });

    test('a file from a newer app is refused and not touched', () async {
      writeVersion1();
      sqlite3.open(path)
        ..userVersion = LocalDatabase.currentVersion + 1
        ..dispose();
      final before = File(path).readAsBytesSync();
      await expectLater(
        openLocalDatabase(path),
        throwsA(isA<DatabaseTooNew>()),
      );
      expect(File(path).readAsBytesSync(), before);
    });
  });

  test('stored times sort in the order they happened', () {
    const converter = TimeText();
    final times = [
      DateTime.utc(2026, 1, 1),
      DateTime.utc(2026, 1, 1, 0, 0, 0, 0, 1),
      DateTime.utc(2026, 1, 1, 0, 0, 0, 1),
      DateTime.utc(2026, 1, 1, 0, 0, 1),
    ];
    final stored = times.map(converter.toSql).toList();
    expect([...stored]..sort(), stored);
    expect(stored.map(converter.fromSql), times);
  });

  test('enum names are stored the way the server writes them', () {
    const converter = EnumText(EntryKind.values);
    expect(converter.toSql(EntryKind.forgivenByMe), 'forgiven_by_me');
    for (final kind in EntryKind.values) {
      expect(converter.fromSql(converter.toSql(kind)), kind);
    }
  });
}

class _Version2 extends GeneratedDatabase {
  _Version2(super.executor, {required this.fails});

  final bool fails;

  @override
  int get schemaVersion => 2;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      await customStatement('ALTER TABLE notes ADD COLUMN extra TEXT');
      if (fails) throw StateError('The upgrade failed');
    },
  );
}
