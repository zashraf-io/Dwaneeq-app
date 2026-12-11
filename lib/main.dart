import 'dart:io';

import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'account_scope.dart';
import 'app.dart';
import 'data/account.dart';
import 'data/appearance.dart';
import 'data/device_notifications.dart';
import 'data/google_sign_in.dart';
import 'data/reminders.dart';
import 'data/section.dart';
import 'data/server_config.dart';
import 'data/home_widget.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final project = Supabase(url: projectUrl, publicKey: projectPublicKey);
  final AccountKeeper keeper;
  final Directory folder;
  try {
    folder = await getApplicationSupportDirectory();
    keeper = await AccountKeeper.open(
      folder: folder,
      vault: SystemVault(),
      connect: (session, onRenewed) =>
          SignedInServer(project, session, onRenewed: onRenewed),
      endSession: project.signOut,
    );
  } catch (error) {
    runApp(OpenFailedApp(error));
    return;
  }
  runApp(
    AccountScope(
      keeper: keeper,
      overrides: [
        googleSignInWayProvider.overrideWithValue(
          Platform.isAndroid ? AndroidSignIn(project) : BrowserSignIn(project),
        ),
        if (Platform.isAndroid)
          homeWidgetProvider.overrideWithValue(HomeWidget()),
        if (Platform.isAndroid)
          notificationsProvider.overrideWith(
            (ref) => DeviceNotifications(
              onOpened: () =>
                  ref.read(sectionProvider.notifier).open(Section.add),
            ),
          ),
        appearanceFileProvider.overrideWithValue(
          File(p.join(folder.path, 'appearance.json')),
        ),
      ],
      child: const DwaneeqApp(),
    ),
  );
}
