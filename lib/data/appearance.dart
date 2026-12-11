import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ui/look.dart';

typedef Appearance = ({ThemeMode mode, ColourTheme colours});

/// Where this device keeps its appearance. Null keeps it only in memory.
final appearanceFileProvider = Provider<File?>((ref) => null);

final appearanceProvider = NotifierProvider<AppearanceSettings, Appearance>(
  AppearanceSettings.new,
);

/// Belongs to the device, so the phone and the PC can look different.
class AppearanceSettings extends Notifier<Appearance> {
  static const _first = (mode: ThemeMode.dark, colours: ColourTheme.black);

  @override
  Appearance build() {
    final file = ref.watch(appearanceFileProvider);
    if (file == null || !file.existsSync()) return _first;
    try {
      final saved = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      return (
        mode: ThemeMode.values.byName(saved['mode']! as String),
        colours: ColourTheme.values.byName(saved['colours']! as String),
      );
    } catch (_) {
      // Only the look is lost, so a damaged file must not stop the app.
      return _first;
    }
  }

  void choose({ThemeMode? mode, ColourTheme? colours}) {
    state = (mode: mode ?? state.mode, colours: colours ?? state.colours);
    ref
        .read(appearanceFileProvider)
        ?.writeAsStringSync(
          jsonEncode({'mode': state.mode.name, 'colours': state.colours.name}),
        );
  }
}
