import 'dart:convert';
import 'dart:io';

import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:workmanager/workmanager.dart';

import 'account.dart';
import 'google_sign_in.dart';
import 'server_config.dart';

/// Null where the phone does not sync by itself, such as in tests and on
/// Windows.
final backgroundSyncProvider = Provider<BackgroundSync?>((ref) => null);

/// Syncs while the app is closed or in the background.
abstract interface class BackgroundSync {
  /// Syncs every so often while there is a connection.
  Future<void> keepSyncing();

  /// Syncs as soon as there is a connection. For changes that could not be
  /// sent.
  Future<void> syncWhenOnline();
}

const _regularName = 'dwaneeq-sync-regularly';
const _onlineName = 'dwaneeq-sync-when-online';
const _taskName = 'sync';

/// Android's WorkManager decides when the work really runs. It is not earlier
/// than every 15 minutes, and later when the battery is low.
final class AndroidBackgroundSync implements BackgroundSync {
  AndroidBackgroundSync() {
    _ready = Workmanager().initialize(backgroundSyncEntry);
  }

  late final Future<void> _ready;

  static final _needsNetwork = Constraints(networkType: NetworkType.connected);

  @override
  Future<void> keepSyncing() async {
    await _ready;
    await Workmanager().registerPeriodicTask(
      _regularName,
      _taskName,
      frequency: const Duration(minutes: 15),
      constraints: _needsNetwork,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(minutes: 1),
    );
  }

  @override
  Future<void> syncWhenOnline() async {
    await _ready;
    await Workmanager().registerOneOffTask(
      _onlineName,
      _taskName,
      constraints: _needsNetwork,
      existingWorkPolicy: ExistingWorkPolicy.replace,
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(minutes: 1),
    );
  }
}

/// What WorkManager starts. It has no screen, so it makes its own connection
/// to the database and the server.
@pragma('vm:entry-point')
void backgroundSyncEntry() {
  Workmanager().executeTask((task, input) async {
    final project = Supabase(url: projectUrl, publicKey: projectPublicKey);
    return syncInBackground(
      folder: await getApplicationSupportDirectory(),
      vault: SystemVault(),
      connect: (session, onRenewed, reload) => SignedInServer(
        project,
        session,
        onRenewed: onRenewed,
        reload: reload,
      ),
    );
  });
}

/// Sends and fetches the changes of the signed-in account, if there is one.
/// Returns false if it should be tried again soon, because the server could
/// not be reached.
///
/// It only reads the files that the app keeps, and never signs in or out, moves
/// or upgrades them: that is for the app, with its screen.
Future<bool> syncInBackground({
  required Directory folder,
  required Vault vault,
  required SyncServer Function(
    Session session,
    Future<void> Function(Session session) onRenewed,
    Future<Session?> Function() reload,
  )
  connect,
}) async {
  final accountFile = File(p.join(folder.path, 'account.json'));
  if (!accountFile.existsSync()) return true;
  final userId =
      (jsonDecode(accountFile.readAsStringSync())
              as Map<String, dynamic>)['user_id']
          as String;
  final file = File(p.join(folder.path, 'account-$userId.db'));
  if (!file.existsSync()) return true; // The app is still signing in.

  final session = await readStoredSession(vault, userId);
  if (session == null) return true; // Signed out: the app tells the user.

  final LocalDatabase database;
  try {
    database = await openLocalDatabase(file.path, canUpgrade: false);
  } on DatabaseNeedsUpgrade {
    return true; // The app upgrades it when it opens.
  }
  try {
    final server = connect(
      session,
      (renewed) => vault.write(AccountKeeper.sessionName, renewed.encode()),
      () => readStoredSession(vault, userId),
    );
    await SyncEngine(database, server).run();
    return true;
  } on ServerException catch (error) {
    return error.problem != ServerProblem.unreachable;
  } finally {
    await database.close();
  }
}

/// The session in the [vault], if it is of [userId].
Future<Session?> readStoredSession(Vault vault, String userId) async {
  final text = await vault.read(AccountKeeper.sessionName);
  if (text == null) return null;
  final session = Session.decode(text);
  return session.userId == userId ? session : null;
}
