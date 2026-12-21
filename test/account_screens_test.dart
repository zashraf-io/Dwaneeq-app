import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:dwaneeq/account_scope.dart';
import 'package:dwaneeq/app.dart';
import 'package:dwaneeq/data/account.dart';
import 'package:dwaneeq/data/google_sign_in.dart';
import 'package:dwaneeq/data/rates.dart';
import 'package:dwaneeq/data/update.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart' hide Actions;
import 'package:flutter_test/flutter_test.dart';

import 'fake_server.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('signing in, sync problems, inviting and signing out', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360 * 2, 2400 * 2)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final server = FakeServer()..members['owner@example.com'] = true;
    final folder = Directory.systemTemp.createTempSync('dwaneeq_screens');
    late AccountKeeper keeper;

    /// The files are real, so real time must pass.
    Future<void> settle() async {
      for (var i = 0; i < 60; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
    }

    Future<void> tap(String text) async {
      // A slow machine may need longer than one settle to show it.
      for (var i = 0; i < 40 && find.text(text).evaluate().isEmpty; i++) {
        await settle();
      }
      await tester.ensureVisible(find.text(text).last);
      await tester.pump();
      await tester.tap(find.text(text).last);
      await settle();
    }

    await tester.runAsync(() async {
      await server.fill('owner', 'tea');
      keeper = await AccountKeeper.open(
        folder: folder,
        vault: MemoryVault(),
        connect: (session, _) => server.lineOf(session.userId),
      );
    });
    await tester.pumpWidget(
      AccountScope(
        keeper: keeper,
        overrides: [
          googleSignInWayProvider.overrideWithValue(_Google()),
          rateSourceProvider.overrideWithValue((_) async => null),
          releaseSourceProvider.overrideWithValue(() async => null),
        ],
        child: const DwaneeqApp(),
      ),
    );
    await settle();

    await tap('Sign in with Google');
    expect(find.text('Logged today'), findsNothing);
    await tap('Menu');
    await tap('Settings');
    expect(find.text('owner@example.com'), findsOneWidget);
    expect(find.text('Not yet'), findsNothing);

    // The app's own category was sent after signing in. Let that end.
    await settle();
    await settle();
    server.isOffline = true;
    await tap('Sync now');
    expect(find.textContaining('No connection to the server'), findsOneWidget);
    server
      ..isOffline = false
      ..refusal = 'too long';
    await tester.runAsync(() => Actions(keeper.database!).people.add('Ali'));
    await settle();
    await tap('Sync now');
    expect(find.text('too long'), findsOneWidget);
    server.refusal = null;
    await tap('Send again');
    expect(find.text('too long'), findsNothing);

    await tap('People who can join');
    await tap('Invite someone');
    await tester.enterText(find.byType(TextField), ' Friend@Example.com ');
    await tester.tap(find.widgetWithText(FilledButton, 'Invite someone'));
    await settle();
    expect(server.members, containsPair('friend@example.com', true));
    expect(find.text('friend@example.com'), findsOneWidget);
    await tester.pageBack();
    await settle();

    await tap('Sign out');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await settle();
    expect(find.text('Where is your money?'), findsOneWidget);
    expect(server.notesOf('owner'), ['tea']);

    await tester.pumpWidget(const SizedBox());
    // Its streams belong to the test's clock, so that must go on too.
    var isClosed = false;
    keeper.database!.close().then((_) => isClosed = true).ignore();
    await settle();
    expect(isClosed, isTrue);
    folder.deleteSync(recursive: true);
  });
}

final class _Google implements GoogleSignInWay {
  @override
  void cancel() {}

  @override
  Future<Session> signIn() async => Session(
    userId: 'owner',
    email: 'owner@example.com',
    accessToken: '',
    refreshToken: '',
    expiresAt: DateTime(2100),
  );
}
