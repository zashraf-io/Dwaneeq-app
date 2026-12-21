import 'dart:async';
import 'dart:io';

import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'account_scope.dart';
import 'app.dart';
import 'data/account.dart';
import 'data/app_lock.dart';
import 'data/appearance.dart';
import 'data/background_sync.dart';
import 'data/device_notifications.dart';
import 'data/google_sign_in.dart';
import 'data/reminders.dart';
import 'data/section.dart';
import 'data/server_config.dart';
import 'data/home_widget.dart';
import 'data/update.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final project = Supabase(url: projectUrl, publicKey: projectPublicKey);
  final vault = SystemVault();
  final BackgroundSync? backgroundSync = Platform.isAndroid
      ? AndroidBackgroundSync()
      : null;
  final AccountKeeper keeper;
  final Directory folder;
  try {
    folder = await getApplicationSupportDirectory();
    keeper = await AccountKeeper.open(
      folder: folder,
      vault: vault,
      connect: (session, onRenewed) => SignedInServer(
        project,
        session,
        onRenewed: onRenewed,
        // A background job may renew the session while the app is open.
        reload: () => readStoredSession(vault, session.userId),
      ),
      endSession: project.signOut,
    );
  } catch (error) {
    runApp(OpenFailedApp(error));
    return;
  }
  // Failing to plan it must not stop the app. It is planned again at the next
  // start.
  unawaited(
    backgroundSync?.keepSyncing().catchError(
      (Object error) => debugPrint('Background sync was not planned: $error'),
    ),
  );
  runApp(
    AccountScope(
      keeper: keeper,
      overrides: [
        googleSignInWayProvider.overrideWithValue(
          Platform.isAndroid ? AndroidSignIn(project) : BrowserSignIn(project),
        ),
        backgroundSyncProvider.overrideWithValue(backgroundSync),
        if (Platform.isAndroid)
          homeWidgetProvider.overrideWithValue(HomeWidget()),
        if (Platform.isAndroid)
          notificationsProvider.overrideWith(
            (ref) => DeviceNotifications(
              onOpened: () =>
                  ref.read(sectionProvider.notifier).open(Section.add),
            ),
          ),
        if (Platform.isAndroid)
          updateInstallerProvider.overrideWithValue(AndroidInstaller()),
        if (Platform.isWindows)
          updateInstallerProvider.overrideWithValue(WindowsInstaller()),
        updateFolderProvider.overrideWithValue(
          () async => Directory(
            p.join((await getTemporaryDirectory()).path, 'dwaneeq-update'),
          ),
        ),
        if (Platform.isAndroid)
          deviceLockProvider.overrideWithValue(AndroidDeviceLock()),
        appLockFileProvider.overrideWithValue(
          File(p.join(folder.path, 'lock.json')),
        ),
        // One for the whole run, so changing the account does not lock it.
        lockMemoryProvider.overrideWithValue(LockMemory()),
        appearanceFileProvider.overrideWithValue(
          File(p.join(folder.path, 'appearance.json')),
        ),
      ],
      child: const DwaneeqApp(),
    ),
  );
}
