import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_lock.dart';
import '../../data/appearance.dart';
import '../../data/ledger.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../../ui/problems.dart';
import '../account/account_panel.dart';
import '../schedule/schedules_page.dart';
import 'about_panel.dart';
import 'backup.dart';
import 'manage_pages.dart';
import 'reminder_panel.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final profile = ref.watch(profileProvider).value;
    if (profile == null) return const SizedBox.shrink();
    final appearance = ref.watch(appearanceProvider);
    final settings = ref.read(appearanceProvider.notifier);
    final actions = ref.read(actionsProvider).profile;
    final hasEntries = ref.watch(ledgerProvider)?.entries.isNotEmpty ?? true;

    Widget link(IconData icon, String title, Widget page) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => page),
      ),
    );

    return PageBody(
      title: texts.settings,
      children: [
        const AccountPanel(),
        Panel(
          title: texts.look,
          children: [
            Center(
              child: Choices<ThemeMode>(
                items: const [
                  ThemeMode.dark,
                  ThemeMode.light,
                  ThemeMode.system,
                ],
                labelOf: (mode) => switch (mode) {
                  ThemeMode.dark => texts.dark,
                  ThemeMode.light => texts.light,
                  ThemeMode.system => texts.likeDevice,
                },
                selected: appearance.mode,
                onSelected: (mode) => settings.choose(mode: mode),
              ),
            ),
          ],
        ),
        Panel(
          title: texts.theme,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final colours in ColourTheme.values)
                  _ThemeButton(
                    colours: colours,
                    isChosen: colours == appearance.colours,
                    onTap: () => settings.choose(colours: colours),
                  ),
              ],
            ),
          ],
        ),
        Panel(
          title: texts.language,
          children: [
            Center(
              child: Choices<String>(
                items: const ['ar', 'en'],
                labelOf: (language) => language == 'ar' ? 'العربية' : 'English',
                selected: profile.language,
                onSelected: (language) => actions.edit(
                  language: language,
                  reminderTime: profile.reminderTime,
                  headsUpOn: profile.headsUpOn,
                ),
              ),
            ),
          ],
        ),
        ReminderPanel(profile: profile),
        Panel(
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(texts.headsUpSwitch),
              value: profile.headsUpOn,
              onChanged: (isOn) => actions.edit(
                language: profile.language,
                reminderTime: profile.reminderTime,
                headsUpOn: isOn,
              ),
            ),
          ],
        ),
        const _LockPanel(),
        Panel(
          title: texts.mainCurrency,
          children: [
            Center(
              child: OptionMenu<Currency>(
                items: Currency.all,
                labelOf: (currency) => currencyName(context, currency),
                value: profile.baseCurrency,
                onChanged: hasEntries
                    ? null
                    : (currency) => tryAction(
                        context,
                        () => actions.changeBaseCurrency(currency),
                      ),
              ),
            ),
            if (hasEntries)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  texts.problemCurrencyFixed,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: context.look.muted),
                ),
              ),
          ],
        ),
        Panel(
          title: texts.myData,
          children: [
            link(
              Icons.category_outlined,
              texts.categories,
              const CategoriesPage(),
            ),
            link(Icons.people_outline, texts.people, const PeoplePage()),
            link(
              Icons.account_balance_wallet_outlined,
              texts.wallets,
              const WalletsPage(),
            ),
            link(Icons.event_repeat, texts.schedules, const SchedulesPage()),
          ],
        ),
        const BackupPanel(),
        const AboutPanel(),
      ],
    );
  }
}

/// Shows its own colours, so the choice can be seen before it is made.
class _ThemeButton extends StatelessWidget {
  const _ThemeButton({
    required this.colours,
    required this.isChosen,
    required this.onTap,
  });

  final ColourTheme colours;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final look = Look.of(colours, Theme.of(context).brightness);
    return Semantics(
      button: true,
      selected: isChosen,
      child: Material(
        color: look.page,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Look.corner),
          side: BorderSide(
            color: isChosen ? context.look.text : context.look.line,
            width: isChosen ? 2.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: look.chosen,
                    shape: BoxShape.circle,
                  ),
                ),
                Text(switch (colours) {
                  ColourTheme.black => texts.black,
                  ColourTheme.grey => texts.grey,
                  ColourTheme.blue => texts.blue,
                  ColourTheme.green => texts.green,
                  ColourTheme.purple => texts.purple,
                  ColourTheme.red => texts.red,
                  ColourTheme.yellow => texts.yellow,
                }, style: TextStyle(color: look.text)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Only where the phone has a lock the app can ask for.
class _LockPanel extends ConsumerWidget {
  const _LockPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(deviceLockProvider);
    if (lock == null) return const SizedBox.shrink();
    final texts = context.texts;
    return Panel(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(texts.lockSwitch),
          subtitle: Text(texts.lockHelp),
          value: ref.watch(appLockProvider),
          onChanged: (isOn) async {
            final messenger = ScaffoldMessenger.of(context);
            if (!await lock.canUse()) {
              messenger
                ..clearSnackBars()
                ..showSnackBar(SnackBar(content: Text(texts.lockNoneOnPhone)));
              return;
            }
            // Asked both ways, so only the owner can turn it off.
            if (!await lock.unlock(texts.lockReason)) return;
            ref.read(lockMemoryProvider).isUnlocked = true;
            ref.read(appLockProvider.notifier).set(isOn);
          },
        ),
      ],
    );
  }
}
