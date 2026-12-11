import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/appearance.dart';
import 'data/home_widget.dart';
import 'data/ledger.dart';
import 'features/lock/lock_gate.dart';
import 'features/setup/setup_screen.dart';
import 'l10n/texts.dart';
import 'shell.dart';
import 'ui/format.dart';
import 'ui/look.dart';

/// The language chosen on the setup screen. Null follows the device.
final languageBeforeSetupProvider =
    NotifierProvider<LanguageBeforeSetup, String?>(LanguageBeforeSetup.new);

class LanguageBeforeSetup extends Notifier<String?> {
  @override
  String? build() => null;

  void choose(String language) => state = language;
}

class DwaneeqApp extends ConsumerWidget {
  const DwaneeqApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    // It is emptied when the account changes, also before the next setup.
    ref.watch(homeWidgetContentProvider);
    final language =
        profile.value?.language ?? ref.watch(languageBeforeSetupProvider);
    return _Material(
      language: language,
      appearance: ref.watch(appearanceProvider),
      isLockable: true,
      home: switch (profile) {
        AsyncValue(hasError: true, :final error) => OpenFailed(error!),
        AsyncValue(hasValue: false) => const Scaffold(),
        AsyncValue(value: null) => const SetupScreen(),
        _ => const Shell(),
      },
    );
  }
}

/// Shown instead of the app when the database cannot be used.
class OpenFailedApp extends StatelessWidget {
  const OpenFailedApp(this.error, {super.key});

  final Object error;

  @override
  Widget build(BuildContext context) => _Material(home: OpenFailed(error));
}

class _Material extends StatelessWidget {
  const _Material({
    required this.home,
    this.language,
    this.appearance = AppearanceSettings.first,
    this.isLockable = false,
  });

  final Widget home;
  final String? language;
  final Appearance appearance;

  /// Whether the phone's lock may cover it. Not when the app cannot open.
  final bool isLockable;

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => context.texts.appName,
    debugShowCheckedModeBanner: false,
    locale: language == null ? null : Locale(language!),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: Texts.localizationsDelegates,
    theme: Look.of(appearance.colours, Brightness.light).theme,
    darkTheme: Look.of(appearance.colours, Brightness.dark).theme,
    themeMode: appearance.mode,
    builder: isLockable ? (context, child) => LockGate(child: child!) : null,
    home: home,
  );
}

class OpenFailed extends StatelessWidget {
  const OpenFailed(this.error, {super.key});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              texts.openFailed,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(error is DatabaseTooNew ? texts.openTooNew : '$error'),
            const SizedBox(height: 12),
            Text(texts.openFailedText),
          ],
        ),
      ),
    );
  }
}
