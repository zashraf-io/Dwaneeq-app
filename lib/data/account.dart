import 'dart:convert';
import 'dart:io';

import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

/// Null in tests that have no account.
final accountKeeperProvider = Provider<AccountKeeper?>((ref) => null);

/// The system's safe place for keys.
abstract interface class Vault {
  Future<String?> read(String name);
  Future<void> write(String name, String value);
  Future<void> delete(String name);
}

typedef DeviceAccount = ({String userId, String email});

/// Makes the connection of a signed-in user.
typedef Connect =
    SyncServer Function(
      Session session,
      Future<void> Function(Session session) onRenewed,
    );

/// A sign-in that worked, before anything on this device changes.
final class SignInPlan {
  const SignInPlan._(
    this._session, {
    required this.hasDataHere,
    required this.hasDataThere,
    required this.canCombine,
  });

  final Session _session;
  final bool hasDataHere;
  final bool hasDataThere;

  /// False if the two have different main currencies.
  final bool canCombine;

  bool get mustAsk => hasDataHere && hasDataThere;
}

/// Sign in with the account of this device, or sign out first.
final class OtherAccount implements Exception {
  const OtherAccount();
}

/// Decides which database file is open. Each account has its own, and there is
/// one for a user who has not signed in.
///
/// `account.json` says who the files belong to. It is written last when
/// signing in and deleted first when signing out, so closing the app in between
/// never opens the wrong file.
final class AccountKeeper extends ChangeNotifier {
  AccountKeeper._(this._folder, this._vault, this._connect, this._endSession);

  static Future<AccountKeeper> open({
    required Directory folder,
    required Vault vault,
    required Connect connect,
    Future<void> Function(Session session)? endSession,
  }) async {
    final keeper = AccountKeeper._(folder, vault, connect, endSession);
    await keeper._open();
    return keeper;
  }

  /// Where the signed-in session is kept in the [Vault]. A background job
  /// reads it from there too.
  static const sessionName = 'session';

  final Directory _folder;
  final Vault _vault;
  final Connect _connect;
  final Future<void> Function(Session session)? _endSession;

  LocalDatabase? _database;
  DeviceAccount? _account;
  Session? _session;
  SyncServer? _server;
  SyncEngine? _engine;

  /// Grows each time another file or session is used.
  int get generation => _generation;
  int _generation = 0;

  /// Null while changing to another file.
  LocalDatabase? get database => _database;

  /// Why the other file could not be opened.
  Object? get failure => _failure;
  Object? _failure;

  /// Null if nobody has signed in.
  DeviceAccount? get account => _account;

  /// Null if there is no account, or the user must sign in again.
  SyncEngine? get engine => _engine;
  ServerFunctions? get functions =>
      _server == null ? null : ServerFunctions(_server!);

  File get _accountFile => File(p.join(_folder.path, 'account.json'));
  File get _localFile => File(p.join(_folder.path, 'dwaneeq.db'));
  File _fileOf(String userId) =>
      File(p.join(_folder.path, 'account-$userId.db'));

  Future<void> _open() async {
    _account = null;
    if (_accountFile.existsSync()) {
      final json =
          jsonDecode(_accountFile.readAsStringSync()) as Map<String, dynamic>;
      _account = (
        userId: json['user_id'] as String,
        email: json['email'] as String,
      );
    }
    var file = _localFile;
    if (_account case final account?) {
      file = _fileOf(account.userId);
      // The app was closed before the last step of signing in.
      if (file.existsSync()) {
        _delete(_localFile);
      } else if (_localFile.existsSync()) {
        _move(_localFile, file);
      }
    }
    final database = await openLocalDatabase(file.path);
    _useSession(database, await _savedSession());
    _database = database;
    _generation++;
    notifyListeners();
  }

  Future<Session?> _savedSession() async {
    if (_account == null) return null;
    try {
      final text = await _vault.read(sessionName);
      final session = text == null ? null : Session.decode(text);
      return session?.userId == _account!.userId ? session : null;
    } catch (_) {
      // The keys are unreadable, for example after a change of Windows
      // password. Signing in again replaces them.
      return null;
    }
  }

  void _useSession(LocalDatabase database, Session? session) {
    _session = session;
    _server = session == null ? null : _connect(session, _onRenewed);
    _engine = session == null ? null : SyncEngine(database, _server!);
  }

  Future<void> _onRenewed(Session session) async {
    if (session.userId != _account?.userId) return;
    _session = session;
    await _vault.write(sessionName, session.encode());
  }

  /// Checks a new session. Nothing on this device changes yet.
  Future<SignInPlan> plan(Session session) async {
    if (_account != null && _account!.userId != session.userId) {
      throw const OtherAccount();
    }
    final account = await ServerFunctions(
      _connect(session, (_) async {}),
    ).account();
    final profile = await Actions(_database!).read.profile.get();
    return SignInPlan._(
      session,
      hasDataHere: _account == null && profile != null,
      hasDataThere: account.baseCurrency != null,
      canCombine:
          profile == null || account.baseCurrency == profile.baseCurrency.code,
    );
  }

  /// Signs in. If both sides have data, [combine] adds what is on this device
  /// to the account; otherwise it is removed from the device.
  Future<void> signIn(SignInPlan plan, {bool combine = false}) async {
    final session = plan._session;
    final isSame = _account?.userId == session.userId;
    if (!isSame && plan.hasDataThere) {
      await _prepare(session, plan, combine: combine);
    }
    await _vault.write(sessionName, session.encode());
    if (!isSame) {
      _writeAccount((userId: session.userId, email: session.email));
    }
    await _reopen();
  }

  /// Fetches the account's data into its own file, before it is used.
  Future<void> _prepare(
    Session session,
    SignInPlan plan, {
    required bool combine,
  }) async {
    final file = _fileOf(session.userId);
    _delete(file);
    final database = await openLocalDatabase(file.path);
    try {
      await SyncEngine(database, _connect(session, (_) async {})).run();
      if (combine && plan.hasDataHere) {
        final copy = await Actions(_database!).backup.export();
        await Actions(database).backup.import(copy);
      }
    } catch (_) {
      await database.close();
      _delete(file);
      rethrow;
    }
    await database.close();
  }

  /// Removes the account and its data from this device.
  Future<void> signOut() async {
    final session = _session;
    if (session != null) {
      try {
        await _endSession?.call(session);
      } on ServerException {
        // Offline. The keys are deleted here, and end by themselves.
      }
    }
    await _leave();
  }

  /// Deletes the account and its data from the server and this device.
  Future<void> deleteAccount() async {
    await _engine?.finish();
    await functions!.deleteMyAccount();
    await _leave();
  }

  Future<void> _leave() async {
    final userId = _account!.userId;
    _accountFile.deleteSync();
    await _vault.delete(sessionName);
    await _reopen(remove: _fileOf(userId));
  }

  /// Removes everything, for a user who has not signed in.
  Future<void> startOver() async {
    assert(_account == null);
    await _reopen(remove: _localFile);
  }

  Future<void> _reopen({File? remove}) async {
    final old = _database;
    final engine = _engine;
    _database = null;
    notifyListeners();
    await engine?.finish();
    await old?.close();
    try {
      if (remove != null) _delete(remove);
      await _open();
    } catch (error) {
      _failure = error;
      notifyListeners();
    }
  }

  void _writeAccount(DeviceAccount account) {
    // Renaming replaces the file in one step.
    File('${_accountFile.path}.new')
      ..writeAsStringSync(
        jsonEncode({'user_id': account.userId, 'email': account.email}),
        flush: true,
      )
      ..renameSync(_accountFile.path);
  }

  static void _delete(File file) {
    for (final suffix in ['', '-wal', '-shm']) {
      final part = File('${file.path}$suffix');
      if (part.existsSync()) part.deleteSync();
    }
  }

  static void _move(File from, File to) {
    // The main file is last: until then, this is repeated at the next start.
    for (final suffix in ['-wal', '-shm', '']) {
      final part = File('${from.path}$suffix');
      if (part.existsSync()) part.renameSync('${to.path}$suffix');
    }
  }
}
