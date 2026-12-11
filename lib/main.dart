import 'dart:io';

import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart' hide Actions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'data/appearance.dart';
import 'data/ledger.dart';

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
        appearanceFileProvider.overrideWithValue(
          File(p.join(folder.path, 'appearance.json')),
        ),
      ],
      child: const DwaneeqApp(),
    ),
  );
}
