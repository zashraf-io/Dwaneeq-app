import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../data/account.dart';
import '../../data/ledger.dart';
import '../../ui/format.dart';
import '../../ui/panels.dart';
import '../account/account_panel.dart';
import '../wallet/wallet_dialogs.dart';

/// Shown once, before anything is saved.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  Currency _base = Currency.egp;
  bool _isSaving = false;

  /// Null until the user changes it: a single empty Cash wallet.
  List<WalletInput>? _wallets;

  late final _today = CalendarDate.fromLocal(ref.read(clockProvider)());

  List<WalletInput> get _shown =>
      _wallets ??
      [
        WalletInput(
          name: context.texts.cashName,
          type: WalletType.cash,
          opening: Money.zero(_base),
          openingDate: _today,
        ),
      ];

  Future<void> _edit([int? index]) => showWalletDialog(
    context,
    base: _base,
    today: _today,
    initial: index == null ? null : _shown[index],
    save: (wallet) async {
      final name = wallet.name.trim();
      if (name.isEmpty) throw const ActionRefused(ActionProblem.nameEmpty);
      for (final (other, item) in _shown.indexed) {
        if (other != index && comparable(item.name) == comparable(name)) {
          throw const ActionRefused(ActionProblem.nameTaken);
        }
      }
      setState(() {
        final wallets = [..._shown];
        if (index == null) {
          wallets.add(wallet);
        } else {
          wallets[index] = wallet;
        }
        _wallets = wallets;
      });
    },
  );

  Future<void> _start() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final messenger = ScaffoldMessenger.of(context);
    final texts = context.texts;
    try {
      await ref
          .read(actionsProvider)
          .profile
          .setUp(
            baseCurrency: _base,
            language: Localizations.localeOf(context).languageCode,
            wallets: _shown,
          );
    } on ActionRefused {
      messenger.showSnackBar(SnackBar(content: Text(texts.problemOther)));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final wallets = _shown;
    final keeper = ref.watch(accountKeeperProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () => ref
                          .read(languageBeforeSetupProvider.notifier)
                          .choose(context.isArabic ? 'en' : 'ar'),
                      child: Text(context.isArabic ? 'English' : 'العربية'),
                    ),
                  ),
                  Image.asset(
                    'assets/logo.png',
                    height: 110,
                    excludeFromSemantics: true,
                  ),
                  PageTitle(texts.welcome),
                  Text(texts.welcomeText, textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  if (keeper != null && keeper.account == null)
                    Panel(
                      title: texts.signInShort,
                      children: [SignInButton(label: texts.signIn)],
                    ),
                  Panel(
                    children: [
                      DropdownButtonFormField<Currency>(
                        isExpanded: true,
                        initialValue: _base,
                        decoration: InputDecoration(
                          labelText: texts.mainCurrency,
                          helperText: texts.mainCurrencyHelp,
                          helperMaxLines: 3,
                        ),
                        items: [
                          for (final currency in Currency.all)
                            DropdownMenuItem(
                              value: currency,
                              child: Text(currencyName(context, currency)),
                            ),
                        ],
                        // Rates typed for wallets belong to the chosen currency.
                        onChanged: _wallets != null
                            ? null
                            : (currency) => setState(() => _base = currency!),
                      ),
                    ],
                  ),
                  Panel(
                    title: texts.wallets,
                    children: [
                      for (final (index, wallet) in wallets.indexed)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(walletIcon(wallet.type)),
                          title: Text(wallet.name),
                          subtitle: Text(formatMoney(context, wallet.opening)),
                          trailing: wallets.length == 1
                              ? const Icon(Icons.edit_outlined)
                              : IconButton(
                                  tooltip: texts.remove,
                                  icon: const Icon(Icons.close),
                                  onPressed: () => setState(
                                    () =>
                                        _wallets = [...wallets]
                                          ..removeAt(index),
                                  ),
                                ),
                          onTap: () => _edit(index),
                        ),
                      TextButton.icon(
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(texts.addWallet),
                        onPressed: _edit,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSaving ? null : _start,
                  child: Text(texts.start),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
