import 'dart:convert';
import 'dart:typed_data';

import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/csv.dart';
import '../../data/ledger.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';

/// Asks for a file and returns its text. Null if none was chosen.
final openFileProvider = Provider<Future<String?> Function()>(
  (ref) => () async {
    final file = await FilePicker.pickFile();
    return file == null ? null : utf8.decode(await file.readAsBytes());
  },
);

/// Saves text where the user chooses. False if they did not.
final saveFileProvider =
    Provider<Future<bool> Function(String name, String text)>(
      (ref) => (name, text) async {
        final saved = await FilePicker.saveFile(
          fileName: name,
          bytes: Uint8List.fromList(utf8.encode(text)),
          mimeType: name.endsWith('.csv') ? 'text/csv' : 'application/json',
        );
        return saved != null;
      },
    );

/// Saves a full copy to a file, and adds what another copy has.
class BackupPanel extends ConsumerStatefulWidget {
  const BackupPanel({super.key});

  @override
  ConsumerState<BackupPanel> createState() => _BackupPanelState();
}

class _BackupPanelState extends ConsumerState<BackupPanel> {
  bool _isBusy = false;

  void _tell(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<void> Function() work) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    final texts = context.texts;
    try {
      await work();
    } on BackupUnreadable catch (unreadable) {
      _tell(
        unreadable.fault == BackupFault.tooNew
            ? texts.problemFileNew
            : texts.problemFile,
      );
    } on FormatException {
      _tell(texts.problemFile);
    } on ImportRefused catch (refused) {
      _tell(texts.problemFileRows('${refused.invalid.length}'));
    } on ActionRefused catch (refused) {
      _tell(
        refused.problem == ActionProblem.baseCurrencyFixed
            ? texts.problemFileCurrency
            : texts.problemOther,
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _export() => _run(() async {
    final texts = context.texts;
    final text = await ref.read(actionsProvider).backup.export();
    final today = CalendarDate.fromLocal(ref.read(clockProvider)());
    final name = 'backup-$today.dwaneeq.json';
    if (await ref.read(saveFileProvider)(name, text)) _tell(texts.exported);
  });

  Future<void> _exportCsv() => _run(() async {
    final ledger = ref.read(ledgerProvider);
    if (ledger == null) return;
    final texts = context.texts;
    final text = entriesCsv(
      ledger,
      headers: [
        texts.date,
        texts.filterKind,
        texts.amount,
        texts.currency,
        '${texts.amount} (${ledger.base.code})',
        texts.category,
        texts.subcategory,
        texts.person,
        texts.wallet,
        texts.toWallet,
        '${texts.amount} (${texts.toWallet})',
        '${texts.currency} (${texts.toWallet})',
        texts.note,
      ],
      kindName: (kind) => switch (kind) {
        EntryKind.expense => texts.expense,
        EntryKind.income => texts.income,
        EntryKind.refund => texts.refund,
        EntryKind.transfer => texts.transfer,
        EntryKind.given => texts.given,
        EntryKind.received => texts.received,
        EntryKind.forgivenByMe => texts.forgivenByMe,
        EntryKind.forgivenToMe => texts.forgivenToMe,
        EntryKind.adjustDown => texts.unrecorded,
        EntryKind.adjustUp => texts.correction,
      },
    );
    final today = CalendarDate.fromLocal(ref.read(clockProvider)());
    if (await ref.read(saveFileProvider)('dwaneeq-$today.csv', text)) {
      _tell(texts.exported);
    }
  });

  Future<void> _import() => _run(() async {
    final texts = context.texts;
    final text = await ref.read(openFileProvider)();
    if (text == null || !mounted) return;
    final backup = ref.read(actionsProvider).backup;
    final preview = await backup.preview(text);
    if (preview.invalid.isNotEmpty) throw ImportRefused(preview.invalid);
    if (preview.newCount == 0) return _tell(texts.importNothing);
    if (!mounted) return;
    final isWanted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(texts.importTitle),
        content: Text(
          texts.importText(
            '${preview.newRows['entries'] ?? 0}',
            '${preview.alreadyPresent}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(texts.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(texts.importAdd),
          ),
        ],
      ),
    );
    if (isWanted != true) return;
    await backup.import(text);
    _tell(texts.imported);
  });

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Panel(
      title: texts.backup,
      children: [
        Text(
          texts.backupHelp,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: context.look.muted),
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: TextButton(
                onPressed: _isBusy ? null : _export,
                child: Text(texts.export),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: _isBusy ? null : _import,
                child: Text(texts.importFile),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _isBusy ? null : _exportCsv,
          child: Text(texts.exportCsv),
        ),
      ],
    );
  }
}
