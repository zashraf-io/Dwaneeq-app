import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:dwaneeq/data/account.dart';
import 'package:dwaneeq/data/background_sync.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_server.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory folder;
  late FakeServer server;
  late MemoryVault vault;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('dwaneeq_background');
    server = FakeServer();
    vault = MemoryVault();
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Session session(String userId) => Session(
    userId: userId,
    email: '$userId@example.com',
    accessToken: '',
    refreshToken: 'refresh',
    expiresAt: DateTime(2100),
  );

  Future<bool> runJob() => syncInBackground(
    folder: folder,
    vault: vault,
    connect: (session, _, _) => server.lineOf(session.userId),
  );

  /// The app signs in, saves a note, and is closed with it not sent.
  Future<void> closeAppWithUnsentNote() async {
    final keeper = await AccountKeeper.open(
      folder: folder,
      vault: vault,
      connect: (session, _) => server.lineOf(session.userId),
    );
    await keeper.signIn(await keeper.plan(session('a')));
    await fillWith(Actions(keeper.database!), 'bread');
    await keeper.database!.close();
  }

  test('sends what the closed app did not send', () async {
    await closeAppWithUnsentNote();
    expect(server.notesOf('a'), isEmpty);
    expect(await runJob(), isTrue);
    expect(server.notesOf('a'), ['bread']);
  });

  test('asks to be tried again when there is no connection', () async {
    await closeAppWithUnsentNote();
    server.isOffline = true;
    expect(await runJob(), isFalse);
    expect(server.notesOf('a'), isEmpty);
    server.isOffline = false;
    expect(await runJob(), isTrue);
    expect(server.notesOf('a'), ['bread']);
  });

  test('does nothing without an account or a session', () async {
    expect(await runJob(), isTrue);
    await closeAppWithUnsentNote();
    await vault.delete(AccountKeeper.sessionName);
    expect(await runJob(), isTrue);
    expect(server.notesOf('a'), isEmpty);
  });
}
