@Timeout(Duration(minutes: 3))
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:test/test.dart';
import 'package:uuid/uuid.dart';

import 'helpers.dart';

/// The server's real SQL, in a Postgres without installing one.
final _tests = Directory('../../supabase/tests');
final _canRun = Directory('${_tests.path}/node_modules').existsSync();

late String _url;

void main() {
  // Each simulated device has its own.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  if (!_canRun && Platform.environment['CI'] != null) {
    test('the server tests are installed', () => fail('Run npm ci first'));
  }
  group('sync', _syncTests, skip: _canRun ? null : 'npm ci in supabase/tests');
  group('session', _sessionTests);
}

void _syncTests() {
  late Process process;
  setUpAll(() async {
    process = await Process.start('node', [
      'server.js',
    ], workingDirectory: _tests.path);
    process.stderr.transform(utf8.decoder).listen(stderr.write);
    final port = await process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .first;
    _url = 'http://127.0.0.1:$port';
  });
  tearDownAll(() => process.kill());

  test('a new device gets everything, and changes go both ways', () async {
    final user = await _newUser();
    final phone = _Device(user);
    final cash = await startWithCash(phone.actions);
    await phone.actions.entries.add([_spend(cash, '25.50', note: 'شاي')]);
    expect((await phone.status).waiting, 2);
    await phone.sync();
    expect((await phone.status).waiting, 0);
    expect((await phone.status).lastSyncAt, isNotNull);

    final pc = _Device(user);
    await pc.sync();
    await _expectSame(phone, pc);
    final entry = (await pc.actions.read.entries().get()).single;
    expect(entry.note, 'شاي');

    await pc.actions.entries.edit(entry.id, [
      _spend(cash, '30', id: entry.id, note: 'شاي'),
    ]);
    await pc.sync();
    await phone.sync();
    expect((await phone.actions.read.entries().get()).single.amount, e('30'));
    await _expectSame(phone, pc);
  });

  test('delete wins over an edit, and a restore brings the row back', () async {
    final (phone, pc, cash) = await _twoDevices();
    final id = (await phone.actions.entries.add([
      _spend(cash, '10'),
    ])).single.id;
    await _settle([phone, pc]);

    await phone.actions.entries.delete(id);
    await pc.actions.entries.edit(id, [_spend(cash, '99', id: id)]);
    await _settle([phone, pc]);
    expect(await pc.actions.read.entries().get(), isEmpty);
    await _expectSame(phone, pc);

    await pc.actions.entries.restore(id);
    await _settle([pc, phone]);
    expect(await phone.actions.read.entries().get(), hasLength(1));
    await _expectSame(phone, pc);
  });

  test('a bill confirmed on both devices is paid once', () async {
    final (phone, pc, cash) = await _twoDevices();
    final today = CalendarDate.fromLocal(DateTime.now());
    final bill = await phone.actions.schedules.add(
      ScheduleInput(
        name: 'Internet',
        kind: EntryKind.expense,
        amount: e('500'),
        startOn: today,
        unit: RepeatUnit.month,
        walletId: cash,
      ),
    );
    await _settle([phone, pc]);
    for (final device in [phone, pc]) {
      await device.actions.schedules.confirm(
        bill,
        today,
        _spend(cash, '500', on: today),
      );
    }
    await _settle([phone, pc]);
    expect(await phone.actions.read.entries().get(), hasLength(1));
    await _expectSame(phone, pc);
  });

  test('a change that comes during a run is not overwritten', () async {
    final (phone, pc, cash) = await _twoDevices();
    final id = (await phone.actions.entries.add([
      _spend(cash, '10'),
    ])).single.id;
    await _settle([phone, pc]);

    await phone.actions.entries.edit(id, [_spend(cash, '20', id: id)]);
    phone.line.onAnswer = () async {
      phone.line.onAnswer = null;
      await phone.actions.entries.edit(id, [_spend(cash, '30', id: id)]);
    };
    await phone.sync();
    expect((await phone.actions.read.entries().get()).single.amount, e('30'));
    await _settle([phone, pc]);
    expect((await pc.actions.read.entries().get()).single.amount, e('30'));
    await _expectSame(phone, pc);
  });

  test('a refused change stays visible and does not stop the others', () async {
    final (phone, pc, cash) = await _twoDevices();
    // The server allows 5,000 letters.
    await phone.actions.entries.add([_spend(cash, '1', note: 'x' * 5001)]);
    await phone.actions.entries.add([_spend(cash, '2')]);
    await _settle([phone, pc]);
    expect((await phone.status).waiting, 0);
    expect((await phone.status).refused.single.reason, contains('note'));
    expect((await pc.actions.read.entries().get()).single.amount, e('2'));
    expect(await phone.actions.read.entries().get(), hasLength(2));

    await phone.engine.retryRefused();
    expect((await phone.status).waiting, 1);
    await phone.sync();
    expect((await phone.status).refused, hasLength(1));

    await phone.engine.dropRefused();
    await phone.sync();
    expect((await phone.status).refused, isEmpty);
    await _expectSame(phone, pc);
  });

  test('dropping a refused edit brings back what the server has', () async {
    final (phone, pc, cash) = await _twoDevices();
    final id = (await phone.actions.entries.add([_spend(cash, '7')])).single.id;
    await _settle([phone, pc]);
    await phone.actions.entries.edit(id, [
      _spend(cash, '8', id: id, note: 'x' * 5001),
    ]);
    await phone.sync();
    await phone.engine.dropRefused();
    await phone.sync();
    expect((await phone.actions.read.entries().get()).single.amount, e('7'));
    await _expectSame(phone, pc);
  });

  test('a large import is sent as one change and fetched in pages', () async {
    final (phone, pc, cash) = await _twoDevices();
    await phone.actions.entries.addAll([
      for (var i = 1; i <= 1300; i++) [_spend(cash, '$i')],
    ]);
    await _settle([phone, pc]);
    expect(await pc.actions.read.entries().get(), hasLength(1300));
    await _expectSame(phone, pc);
  });

  for (var seed = 1; seed <= 6; seed++) {
    test(
      'random work on three devices, with lost answers (seed $seed)',
      () async {
        final random = Random(seed);
        final (phone, pc, _) = await _twoDevices();
        final tablet = _Device(phone.user);
        final devices = [phone, pc, tablet];
        await tablet.sync();
        for (final device in devices) {
          device.line.random = random;
        }
        var added = 0;
        for (var step = 0; step < 150; step++) {
          final device = devices[random.nextInt(devices.length)];
          if (random.nextInt(4) == 0) {
            try {
              await device.sync();
            } on ServerException {
              // It is offline, or the answer was lost.
            }
          } else if (await _doSomething(device.actions, random, 'n$step')) {
            added++;
          }
        }
        for (final device in devices) {
          device.line.random = null;
        }
        await _settle([...devices, ...devices]);
        await _expectSame(phone, pc);
        await _expectSame(phone, tablet);
        expect((await phone.status).refused, isEmpty);
        // Nothing is lost or doubled.
        final rows = await phone.db.select(phone.db.entries).get();
        expect(rows, hasLength(added));
      },
    );
  }

  test('only invited people can sync', () async {
    final stranger = _Device(await _newUser(invited: false));
    await startWithCash(stranger.actions);
    await expectLater(
      stranger.sync(),
      throwsA(_problem(ServerProblem.notInvited)),
    );
    expect((await stranger.status).waiting, 1);
  });

  test('the owner invites people, and an account can be deleted', () async {
    final owner = _Device(await _newUser(owner: true));
    final functions = ServerFunctions(owner.line);
    expect((await functions.account()).isOwner, isTrue);
    expect((await functions.account()).baseCurrency, isNull);
    final name = '${const Uuid().v4()}@example.com';
    await functions.setMember(name, isActive: true);
    final member = (await functions.members()).firstWhere(
      (member) => member.email == name,
    );
    expect(member.active, isTrue);
    expect(member.hasJoined, isFalse);

    await startWithCash(owner.actions);
    await owner.sync();
    expect((await functions.account()).baseCurrency, 'EGP');
    await functions.deleteMyAccount();
    await expectLater(functions.account(), throwsA(isA<ServerException>()));
  });

  test('market rates come from the server, only whole days', () async {
    final day = CalendarDate.parse('2031-05-01');
    final partDay = CalendarDate.parse('2031-05-02');
    final codes = [
      for (final c in Currency.all)
        if (c != Currency.usd) c.code,
    ];
    await _post('/test/rates', {
      'rates': [
        for (final (i, code) in codes.indexed)
          {'rate_on': '$day', 'currency': code, 'per_usd': '${i + 1}.12345678'},
        {'rate_on': '$partDay', 'currency': 'EGP', 'per_usd': '51'},
      ],
    });
    final functions = ServerFunctions(_Device(await _newUser()).line);
    final found = await functions.marketRates([
      day,
      partDay,
      CalendarDate.parse('2031-05-03'),
    ]);
    expect(found.keys, [day]);
    final egp = found[day]!.singleWhere((r) => r.currency == Currency.egp);
    expect(egp.perUsd, Rate.parse('${codes.indexOf('EGP') + 1}.12345678'));
    expect(await functions.marketRates(const []), isEmpty);
  });
}

void _sessionTests() {
  late HttpServer server;
  late Supabase project;
  late DateTime now;
  final requests = <String>[];
  late (int, String) Function(HttpRequest request) answer;

  setUp(() async {
    now = DateTime.utc(2026, 12, 11, 12);
    requests.clear();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await utf8.decodeStream(request);
      requests.add('${request.uri} $body');
      final (status, text) = answer(request);
      request.response
        ..statusCode = status
        ..write(text);
      await request.response.close();
    });
    project = Supabase(
      url: 'http://127.0.0.1:${server.port}',
      publicKey: 'public',
      now: () => now,
    );
  });
  tearDown(() => server.close(force: true));

  String session(String name) => jsonEncode({
    'access_token': 'access-$name',
    'refresh_token': 'refresh-$name',
    'expires_in': 3600,
    'user': {'id': 'me', 'email': 'me@example.com'},
  });

  test('is renewed before it ends, once for several calls', () async {
    answer = (request) => request.uri.path.startsWith('/auth/')
        ? (200, session('2'))
        : (200, '"${request.headers.value('authorization')}"');
    final first = Session.decode(
      Session(
        userId: 'me',
        email: 'me@example.com',
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
        expiresAt: now.add(const Duration(seconds: 30)),
      ).encode(),
    );
    final stored = <String>[];
    final signedIn = SignedInServer(
      project,
      first,
      now: () => now,
      onRenewed: (session) async => stored.add(session.refreshToken),
    );
    final answers = await Future.wait([
      signedIn.call('a', const {}),
      signedIn.call('b', const {}),
    ]);
    expect(answers, ['Bearer access-2', 'Bearer access-2']);
    expect(stored, ['refresh-2']);
    expect(requests.where((r) => r.startsWith('/auth/')), [
      '/auth/v1/token?grant_type=refresh_token {"refresh_token":"refresh-1"}',
    ]);
  });

  test('takes a session that another part of the app renewed', () async {
    answer = (request) => request.uri.path.startsWith('/auth/')
        ? (200, session('3'))
        : (200, '"${request.headers.value('authorization')}"');
    Session make(String name, Duration lasts) => Session(
      userId: 'me',
      email: 'me@example.com',
      accessToken: 'access-$name',
      refreshToken: 'refresh-$name',
      expiresAt: now.add(lasts),
    );
    final stored = <String>[];
    var saved = make('1', const Duration(seconds: 30));
    final signedIn = SignedInServer(
      project,
      saved,
      now: () => now,
      reload: () async => saved,
      onRenewed: (session) async => stored.add(session.refreshToken),
    );
    // A background job renewed it, so the old key is used up.
    saved = make('2', const Duration(hours: 1));
    expect(await signedIn.call('a', const {}), 'Bearer access-2');
    expect(requests.where((r) => r.startsWith('/auth/')), isEmpty);
    expect(stored, isEmpty);

    // Nobody else renewed it, or the stored one has ended too: this renews,
    // from the newest key.
    now = now.add(const Duration(hours: 2));
    saved = make('2', const Duration(hours: 1));
    expect(await signedIn.call('b', const {}), 'Bearer access-3');
    expect(requests.where((r) => r.startsWith('/auth/')), [
      '/auth/v1/token?grant_type=refresh_token {"refresh_token":"refresh-2"}',
    ]);
    expect(stored, ['refresh-3']);
  });

  test('tells the problems apart', () async {
    Future<void> expectProblem(int status, String text, ServerProblem problem) {
      answer = (_) => (status, text);
      return expectLater(
        project.callFunction(
          Session(
            userId: '',
            email: '',
            accessToken: '',
            refreshToken: '',
            expiresAt: now,
          ),
          'f',
          const {},
        ),
        throwsA(_problem(problem)),
      );
    }

    await expectProblem(
      400,
      '{"code":"P0001","message":"not_a_member"}',
      ServerProblem.notInvited,
    );
    await expectProblem(
      400,
      '{"code":"P0001","message":"app_too_old"}',
      ServerProblem.appTooOld,
    );
    await expectProblem(401, '{"message":"JWT"}', ServerProblem.signedOut);
    await expectProblem(503, '{"message":"x"}', ServerProblem.unreachable);
    await expectProblem(200, '<html>Wi-Fi</html>', ServerProblem.unreachable);
    await expectProblem(404, '{"message":"no f"}', ServerProblem.broken);
    final port = server.port;
    await server.close(force: true);
    await expectLater(
      Supabase(
        url: 'http://127.0.0.1:$port',
        publicKey: '',
      ).signInWithGoogle(''),
      throwsA(_problem(ServerProblem.unreachable)),
    );
  });
}

Matcher _problem(ServerProblem problem) =>
    isA<ServerException>().having((e) => e.problem, 'problem', problem);

/// The connection of one device. With [random] it sometimes fails, before or
/// after the server has done its work.
final class _Line implements SyncServer {
  _Line(this.user);

  final String user;
  Random? random;
  Future<void> Function()? onAnswer;

  late final _project = Supabase(url: _url, publicKey: 'public');

  @override
  Future<Object?> call(String function, Map<String, Object?> arguments) async {
    const lost = ServerException(ServerProblem.unreachable, 'test');
    if (random?.nextInt(5) == 0) throw lost;
    final answer = await _project.callFunction(
      Session(
        userId: user,
        email: '',
        accessToken: user,
        refreshToken: '',
        expiresAt: DateTime(2100),
      ),
      function,
      arguments,
    );
    if (random?.nextInt(4) == 0) throw lost;
    await onAnswer?.call();
    return answer;
  }
}

final class _Device {
  _Device(this.user) {
    addTearDown(db.close);
  }

  final String user;
  final db = LocalDatabase(NativeDatabase.memory());
  late final line = _Line(user);
  late final actions = Actions(db);
  late final engine = SyncEngine(db, line);

  Future<void> sync() => engine.run();
  Future<SyncStatus> get status => SyncEngine.status(db);
}

Future<String> _newUser({bool invited = true, bool owner = false}) async {
  final id = const Uuid().v4();
  await _post('/test/user', {
    'id': id,
    'email': '$id@example.com',
    'invited': invited,
    'owner': owner,
  });
  return id;
}

/// Does what only the tests may do on the test server.
Future<void> _post(String path, Map<String, Object?> body) async {
  final client = HttpClient();
  final request = await client.postUrl(Uri.parse('$_url$path'));
  request.write(jsonEncode(body));
  final response = await request.close();
  expect(response.statusCode, 200);
  await response.drain<void>();
  client.close();
}

Future<(_Device, _Device, String)> _twoDevices() async {
  final user = await _newUser();
  final phone = _Device(user);
  final pc = _Device(user);
  final cash = await startWithCash(phone.actions);
  await _settle([phone, pc]);
  return (phone, pc, cash);
}

/// Until every device has what the others sent.
Future<void> _settle(List<_Device> devices) async {
  for (final device in [...devices, ...devices]) {
    await device.sync();
  }
}

Future<void> _expectSame(_Device a, _Device b) async {
  Future<List<Object?>> all(_Device device) async => [
    for (final table in device.db.syncedTables)
      for (final row
          in await device.db
              .customSelect(
                'SELECT * FROM ${table.actualTableName} ORDER BY id',
              )
              .get())
        '${table.actualTableName} ${row.data}',
  ];
  expect(await all(a), await all(b));
}

EntryInput _spend(
  String walletId,
  String amount, {
  String? id,
  String note = '',
  CalendarDate? on,
  String? categoryId,
}) => EntryInput(
  id: id,
  kind: EntryKind.expense,
  occurredOn: on ?? day('2026-01-10'),
  amount: e(amount),
  walletId: walletId,
  categoryId: categoryId,
  note: note,
);

/// Returns whether an entry was added.
Future<bool> _doSomething(Actions actions, Random random, String name) async {
  T? any<T>(List<T> items) =>
      items.isEmpty ? null : items[random.nextInt(items.length)];
  final wallets = await actions.read.wallets.get();
  final categories = [
    for (final category in await actions.read.categories.get())
      if (category.mergedIntoId == null && !category.isArchived) category,
  ];
  final entry = any(await actions.read.entries().get());
  final wallet = any([
    for (final wallet in wallets)
      if (!wallet.isArchived) wallet,
  ])!;
  final amount = '${1 + random.nextInt(500)}';
  try {
    switch (random.nextInt(10)) {
      case 0:
        await actions.categories.add(name, CategoryType.expense);
      case 1 when categories.length > 1:
        await actions.categories.merge(categories[0].id, categories[1].id);
      case 2 when entry != null:
        await actions.entries.delete(entry.id);
        if (random.nextBool()) await actions.entries.restore(entry.id);
      case 3 || 4 when entry != null:
        await actions.entries.edit(entry.id, [
          _spend(
            wallet.id,
            amount,
            id: entry.id,
            note: name,
            categoryId: any(categories)?.id,
          ),
        ]);
      case 5:
        await actions.wallets.add(
          WalletInput(
            name: name,
            type: WalletType.card,
            opening: e(amount),
            openingDate: day('2026-01-01'),
          ),
        );
      case 6:
        await actions.people.add(name);
      default:
        await actions.entries.add([
          _spend(
            wallet.id,
            amount,
            note: name,
            categoryId: any(categories)?.id,
          ),
        ]);
        return true;
    }
  } on ActionRefused {
    // Not possible with what this device has now.
  }
  return false;
}
