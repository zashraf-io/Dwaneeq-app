import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/home_widget.dart';
import 'data/ledger.dart';
import 'data/rates.dart';
import 'data/reminders.dart';
import 'data/section.dart';
import 'data/sync.dart';
import 'features/add/add_screen.dart';
import 'features/add/shortcuts_panel.dart';
import 'features/calculator/calculator_screen.dart';
import 'features/history/history_screen.dart';
import 'features/home/home_screen.dart';
import 'features/plan/plan_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/stats/stats_screen.dart';
import 'ui/format.dart';
import 'ui/look.dart';

/// The menu and the open section. A wide window always shows the menu.
class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});

  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  final _scaffold = GlobalKey<ScaffoldState>();

  /// Sections are built when first opened, and then kept as they were left.
  final _opened = <Section>{};

  late final AppLifecycleListener _lifecycle;
  late final _homeWidget = ref.read(homeWidgetProvider);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        // Another day may have started.
        ref.invalidate(remindersProvider);
        _onOpen();
      },
    );
    ref.listenManual(remindersProvider, (_, reminders) {
      if (reminders == null) return;
      ref.read(notificationsProvider)?.replace(reminders);
    }, fireImmediately: true);
    _onOpen();
    _homeWidget?.onTapped = _takeTapped;
    _takeTapped();
  }

  @override
  void dispose() {
    _homeWidget?.onTapped = null;
    _lifecycle.dispose();
    super.dispose();
  }

  /// Does what was tapped on the phone's home screen.
  Future<void> _takeTapped() async {
    final tapped = await _homeWidget?.takeTapped();
    if (tapped == null || !mounted) return;
    _open(Section.add);
    final shortcuts = await ref.read(actionsProvider).read.shortcuts.get();
    final shortcut = shortcuts
        .where((shortcut) => shortcut.id == tapped)
        .firstOrNull;
    if (shortcut == null || !mounted) return;
    await useShortcut(ScaffoldMessenger.of(context), ref, shortcut);
  }

  bool _isOpening = false;

  Future<void> _onOpen() async {
    if (_isOpening) return;
    _isOpening = true;
    try {
      // A foreign payment needs a rate, so these come first.
      await ref.read(rateKeeperProvider).refresh();
      if (!mounted) return;
      // Another device may have dealt with a payment already.
      await ref
          .read(syncProvider.notifier)
          .run()
          .timeout(const Duration(seconds: 10), onTimeout: () {});
      if (!mounted) return;
      // After the sync, so that a category made by another device is not
      // made again.
      await ref.read(actionsProvider).categories.ensureBuiltIn();
      if (!mounted) return;
      final saved = await ref.read(actionsProvider).schedules.saveAutomatic();
      if (saved.isEmpty || !mounted) return;
      final names = {for (final entry in saved) entry.note}.join(' · ');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.texts.savedAutomatically(names))),
      );
    } finally {
      _isOpening = false;
    }
  }

  void _open(Section section) {
    FocusScope.of(context).unfocus();
    _scaffold.currentState?.closeDrawer();
    ref.read(sectionProvider.notifier).open(section);
  }

  @override
  Widget build(BuildContext context) {
    final section = ref.watch(sectionProvider);
    _opened.add(section);
    final isWide = MediaQuery.sizeOf(context).width >= 800;
    final content = SafeArea(
      bottom: false,
      child: IndexedStack(
        index: section.index,
        children: [
          for (final each in Section.values)
            _opened.contains(each) ? _screen(each) : const SizedBox.shrink(),
        ],
      ),
    );
    return PopScope(
      canPop: section == Section.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(Section.home);
      },
      child: Scaffold(
        key: _scaffold,
        drawer: isWide
            ? null
            : Drawer(
                child: SafeArea(
                  child: _Menu(section: section, onOpen: _open),
                ),
              ),
        body: isWide
            ? Row(
                children: [
                  Container(
                    width: 220,
                    color: context.look.panel,
                    child: SafeArea(
                      child: _Menu(section: section, onOpen: _open),
                    ),
                  ),
                  Expanded(child: content),
                ],
              )
            : content,
        bottomNavigationBar: isWide
            ? null
            : _BottomBar(
                section: section,
                onOpen: _open,
                onMenu: () => _scaffold.currentState?.openDrawer(),
              ),
      ),
    );
  }

  Widget _screen(Section section) => switch (section) {
    Section.home => const HomeScreen(),
    Section.add => const AddScreen(),
    Section.history => const HistoryScreen(),
    Section.plan => const PlanScreen(),
    Section.stats => const StatsScreen(),
    Section.settings => const SettingsScreen(),
    Section.calculator => const CalculatorScreen(),
  };
}

/// The logo and one button for each section, as in the first Dwaneeq.
class _Menu extends StatelessWidget {
  const _Menu({required this.section, required this.onOpen});

  final Section section;
  final ValueChanged<Section> onOpen;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Image.asset('assets/logo.png', height: 84, excludeFromSemantics: true),
      const SizedBox(height: 4),
      Text(
        context.texts.appName,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: context.look.isDark ? Look.gold : context.look.text,
        ),
      ),
      const SizedBox(height: 20),
      for (final each in Section.values) ...[
        if (each == Section.calculator) const Divider(height: 36),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: _MenuButton(
            icon: _iconOf(each),
            label: switch (each) {
              Section.home => context.texts.homeTitle,
              Section.add => context.texts.addTitle,
              Section.history => context.texts.history,
              Section.plan => context.texts.plan,
              Section.stats => context.texts.stats,
              Section.settings => context.texts.settings,
              Section.calculator => context.texts.calculator,
            },
            isChosen: each == section,
            onTap: () => onOpen(each),
          ),
        ),
      ],
    ],
  );
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.icon,
    required this.label,
    required this.isChosen,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final colour = isChosen ? look.onChosen : look.text;
    return Semantics(
      button: true,
      selected: isChosen,
      child: Material(
        color: isChosen ? look.chosen : look.button,
        borderRadius: BorderRadius.circular(Look.corner),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              spacing: 12,
              children: [
                Icon(icon, size: 20, color: colour),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      color: colour,
                      fontWeight: isChosen ? FontWeight.w700 : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The sections used every day, and the menu for the others.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.section,
    required this.onOpen,
    required this.onMenu,
  });

  final Section section;
  final ValueChanged<Section> onOpen;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    const shown = [Section.home, Section.history, Section.add, Section.stats];
    return ColoredBox(
      color: context.look.panel,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            spacing: 6,
            children: [
              for (final each in shown)
                Expanded(
                  child: _BarButton(
                    icon: _iconOf(each),
                    label: switch (each) {
                      Section.home => texts.home,
                      Section.history => texts.history,
                      Section.add => texts.add,
                      _ => texts.stats,
                    },
                    isChosen: each == section,
                    isGold: each == Section.add,
                    onTap: () => onOpen(each),
                  ),
                ),
              Expanded(
                child: _BarButton(
                  icon: Icons.menu,
                  label: texts.menu,
                  isChosen: !shown.contains(section),
                  onTap: onMenu,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.icon,
    required this.label,
    required this.isChosen,
    required this.onTap,
    this.isGold = false,
  });

  final IconData icon;
  final String label;
  final bool isChosen;
  final VoidCallback onTap;

  /// Makes the most used button easy to find.
  final bool isGold;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final colour = isChosen
        ? look.onChosen
        : isGold
        ? Look.onColour(Look.gold)
        : look.text;
    return Semantics(
      button: true,
      selected: isChosen,
      child: Material(
        color: isChosen
            ? look.chosen
            : isGold
            ? Look.gold
            : look.button,
        borderRadius: BorderRadius.circular(Look.corner),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                Icon(icon, size: 22, color: colour),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: colour,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

IconData _iconOf(Section section) => switch (section) {
  Section.home => Icons.home_outlined,
  Section.add => Icons.add_circle_outline,
  Section.history => Icons.receipt_long_outlined,
  Section.plan => Icons.savings_outlined,
  Section.stats => Icons.bar_chart,
  Section.settings => Icons.settings_outlined,
  Section.calculator => Icons.currency_exchange,
};
