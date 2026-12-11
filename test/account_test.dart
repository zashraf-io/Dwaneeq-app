import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:dwaneeq/data/account.dart';
import 'package:dwaneeq/data/google_sign_in.dart';
import 'package:dwaneeq/data/server_config.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_server.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('account files', () {
    late Directory folder;
    late FakeServer server;
    late MemoryVault vault;
    final open = <AccountKeeper>[];

    setUp(() {
      folder = Directory.systemTemp.createTempSync('dwaneeq_account');
      server = FakeServer();
      vault = MemoryVault();
    });
    tearDown(() async {
      for (final keeper in open) {
        await keeper.database?.close();
      }
      open.clear();
      folder.deleteSync(recursive: true);
    });

    Future<AccountKeeper> start() async {
      final keeper = await AccountKeeper.open(
        folder: folder,
        vault: vault,
        connect: (session, _) => server.lineOf(session.userId),
      );
      open.add(keeper);
      return keeper;
    }

    /// Closes the app and opens it again.
    Future<AccountKeeper> restart(AccountKeeper keeper) async {
      await keeper.database!.close();
      open.remove(keeper);
      return start();
    }

    Set<String> files() => {
      for (final file in folder.listSync())
        if (file.uri.pathSegments.last.endsWith('.db'))
          file.uri.pathSegments.last,
    };

    test('a new account gets the data of the device', () async {
      var keeper = await start();
      await _fill(keeper, 'tea');
      final plan = await keeper.plan(_session('a'));
      expect(plan.mustAsk, isFalse);
      await keeper.signIn(plan);
      expect(files(), {'account-a.db'});
      expect(keeper.account!.email, 'a@example.com');
      expect(await _notes(keeper), ['tea']);
      await keeper.engine!.run();
      expect(server.notesOf('a'), ['tea']);

      keeper = await restart(keeper);
      expect(keeper.account!.userId, 'a');
      expect(keeper.engine, isNotNull);
      expect(await _notes(keeper), ['tea']);
    });

    test('a new device gets the data of the account', () async {
      await server.fill('a', 'tea');
      final keeper = await start();
      final plan = await keeper.plan(_session('a'));
      expect(plan.mustAsk, isFalse);
      await keeper.signIn(plan);
      expect(files(), {'account-a.db'});
      expect(await _notes(keeper), ['tea']);
    });

    test('data on both sides is combined only if wanted', () async {
      await server.fill('a', 'tea');
      var keeper = await start();
      await _fill(keeper, 'bread');
      final plan = await keeper.plan(_session('a'));
      expect(plan.mustAsk, isTrue);
      expect(plan.canCombine, isTrue);
      // Nothing has changed until it is decided.
      expect(keeper.account, isNull);
      expect(await _notes(keeper), ['bread']);

      await keeper.signIn(plan, combine: true);
      expect(await _notes(keeper), unorderedEquals(['tea', 'bread']));
      await keeper.engine!.run();
      expect(server.notesOf('a'), unorderedEquals(['tea', 'bread']));

      await keeper.signOut();
      keeper = await restart(keeper);
      await _fill(keeper, 'milk');
      await keeper.signIn(await keeper.plan(_session('a')));
      expect(await _notes(keeper), unorderedEquals(['tea', 'bread']));
    });

    test('signing out removes the data, and the keys', () async {
      var keeper = await start();
      await _fill(keeper, 'tea');
      await keeper.signIn(await keeper.plan(_session('a')));
      await keeper.engine!.run();
      await keeper.signOut();
      expect(files(), {'dwaneeq.db'});
      expect(vault.values, isEmpty);
      expect(keeper.account, isNull);
      expect(await _notes(keeper), isEmpty);
      keeper = await restart(keeper);
      expect(keeper.account, isNull);
    });

    test(
      'lost keys stop only sync, and another user cannot take over',
      () async {
        var keeper = await start();
        await _fill(keeper, 'tea');
        await keeper.signIn(await keeper.plan(_session('a')));
        vault.values.clear();
        keeper = await restart(keeper);
        expect(keeper.engine, isNull);
        expect(await _notes(keeper), ['tea']);

        await expectLater(
          keeper.plan(_session('b')),
          throwsA(isA<OtherAccount>()),
        );
        await keeper.signIn(await keeper.plan(_session('a')));
        expect(keeper.engine, isNotNull);
        expect(await _notes(keeper), ['tea']);
      },
    );

    test('a first download that fails changes nothing', () async {
      await server.fill('a', 'tea');
      final keeper = await start();
      await _fill(keeper, 'bread');
      final plan = await keeper.plan(_session('a'));
      server.isOffline = true;
      await expectLater(
        keeper.signIn(plan, combine: true),
        throwsA(isA<ServerException>()),
      );
      expect(files(), {'dwaneeq.db'});
      expect(keeper.account, isNull);
      expect(await _notes(keeper), ['bread']);
    });

    test('closing the app during sign-in loses nothing', () async {
      var keeper = await start();
      await _fill(keeper, 'tea');
      // As it is just before the file is renamed.
      File('${folder.path}/account.json').writeAsStringSync(
        jsonEncode({'user_id': 'a', 'email': 'a@example.com'}),
      );
      keeper = await restart(keeper);
      expect(files(), {'account-a.db'});
      expect(await _notes(keeper), ['tea']);
    });

    test('an account can be deleted, and everything can be erased', () async {
      final keeper = await start();
      await _fill(keeper, 'tea');
      await keeper.signIn(await keeper.plan(_session('a')));
      await keeper.engine!.run();
      await keeper.deleteAccount();
      expect(server.notesOf('a'), isEmpty);
      expect(await _notes(keeper), isEmpty);

      await _fill(keeper, 'bread');
      await keeper.startOver();
      expect(await _notes(keeper), isEmpty);
    });
  });

  group('signing in with the browser', () {
    late HttpServer project;
    final requests = <String>[];

    setUp(() async {
      requests.clear();
      project = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      project.listen((request) async {
        requests.add(await utf8.decodeStream(request));
        request.response.write(
          jsonEncode({
            'access_token': 'x',
            'refresh_token': 'y',
            'expires_in': 3600,
            'user': {'id': 'a', 'email': 'a@example.com'},
          }),
        );
        await request.response.close();
      });
    });
    tearDown(() => project.close(force: true));

    BrowserSignIn way(Future<bool> Function(Uri page) open) => BrowserSignIn(
      Supabase(url: 'http://127.0.0.1:${project.port}', publicKey: 'public'),
      open: open,
    );

    Future<void> visit(String address) async {
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(address));
      await (await request.close()).drain<void>();
      client.close();
    }

    test('the code can be used only with the secret of this app', () async {
      late Uri page;
      final session = await way((opened) async {
        page = opened;
        visit(
          '${browserReturnUrl}favicon.ico',
        ).then((_) => visit('$browserReturnUrl?code=123'));
        return true;
      }).signIn();
      expect(session.userId, 'a');
      expect(page.queryParameters['redirect_to'], browserReturnUrl);
      final sent = jsonDecode(requests.single) as Map<String, dynamic>;
      expect(sent['auth_code'], '123');
      final hash = sha256.convert(
        ascii.encode(sent['code_verifier'] as String),
      );
      expect(
        page.queryParameters['code_challenge'],
        base64UrlEncode(hash.bytes).replaceAll('=', ''),
      );
    });

    test('a refusal or a cancel ends the waiting', () async {
      await expectLater(
        way((_) async {
          visit('$browserReturnUrl?error=access_denied').ignore();
          return true;
        }).signIn(),
        throwsA(isA<SignInStopped>()),
      );
      late BrowserSignIn stopped;
      stopped = way((_) async {
        Future(() => stopped.cancel());
        return true;
      });
      await expectLater(stopped.signIn(), throwsA(isA<SignInStopped>()));
      expect(requests, isEmpty);
    });
  });
}

Session _session(String userId) => Session(
  userId: userId,
  email: '$userId@example.com',
  accessToken: '',
  refreshToken: '',
  expiresAt: DateTime(2100),
);

Future<void> _fill(AccountKeeper keeper, String note) =>
    fillWith(Actions(keeper.database!), note);

Future<List<String>> _notes(AccountKeeper keeper) async => [
  for (final entry in await Actions(keeper.database!).read.entries().get())
    entry.note,
];
