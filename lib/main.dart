import 'dart:io';

import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart' hide Actions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'data/appearance.dart';
import 'data/device_notifications.dart';
import 'data/ledger.dart';
import 'data/reminders.dart';
import 'data/section.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final LocalDatabase database;
  final Directory folder;
  try {
    folder = await getApplicationSupportDirectory();
    database = await openLocalDatabase(p.join(folder.path, 'dwaneeq.db'));
  } catch (error) {
    runApp(OpenFailedApp(error));
    return;
  }
  runApp(
    ProviderScope(
      overrides: [
        actionsProvider.overrideWithValue(Actions(database)),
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
