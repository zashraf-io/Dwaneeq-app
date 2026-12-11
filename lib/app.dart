import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/ledger.dart';
import 'features/add/add_screen.dart';
import 'features/history/history_screen.dart';
import 'features/home/home_screen.dart';
import 'features/setup/setup_screen.dart';
import 'l10n/texts.dart';
import 'ui/format.dart';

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
    final language =
        profile.value?.language ?? ref.watch(languageBeforeSetupProvider);
    return _Material(
      language: language,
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
  const _Material({required this.home, this.language});

  final Widget home;
  final String? language;

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => context.texts.appName,
    debugShowCheckedModeBanner: false,
    locale: language == null ? null : Locale(language!),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: Texts.localizationsDelegates,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: home,
  );

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF0B5D57),
      brightness: brightness,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    listTileTheme: const ListTileThemeData(horizontalTitleGap: 12),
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

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});

  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Scaffold(
      appBar: AppBar(
        title: Text([texts.add, texts.home, texts.history][_tab]),
        actions: [
          PopupMenuButton<String>(
            tooltip: texts.language,
            icon: const Icon(Icons.translate),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'ar', child: Text('العربية')),
              PopupMenuItem(value: 'en', child: Text('English')),
            ],
            onSelected: (language) async {
              final profile = ref.read(profileProvider).value;
              if (profile == null) return;
              await ref
                  .read(actionsProvider)
                  .profile
                  .edit(
                    language: language,
                    reminderTime: profile.reminderTime,
                    headsUpOn: profile.headsUpOn,
                  );
            },
          ),
        ],
      ),
      // Keeps what is typed while looking at another tab.
      body: IndexedStack(
        index: _tab,
        children: const [AddScreen(), HomeScreen(), HistoryScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (tab) {
          FocusScope.of(context).unfocus();
          setState(() => _tab = tab);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.add_circle_outline),
            selectedIcon: const Icon(Icons.add_circle),
            label: texts.add,
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet),
            label: texts.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history),
            label: texts.history,
          ),
        ],
      ),
    );
  }
}
