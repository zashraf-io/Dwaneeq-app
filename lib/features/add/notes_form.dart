import 'dart:async';

import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import 'night_question.dart';
import 'notes_page.dart';

/// Where several entries are written as notes. What is typed is kept, also if
/// the app closes.
class NotesForm extends ConsumerStatefulWidget {
  const NotesForm({super.key});

  @override
  ConsumerState<NotesForm> createState() => _NotesFormState();
}

class _NotesFormState extends ConsumerState<NotesForm>
    with AutomaticKeepAliveClientMixin {
  static const _draftName = 'notes';

  final _text = TextEditingController();
  bool _isReportOnly = false;

  /// The choices stay when the page is scrolled.
  @override
  bool get wantKeepAlive => true;

  DraftActions get _drafts => ref.read(actionsProvider).drafts;

  @override
  void initState() {
    super.initState();
    unawaited(_restore());
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    final saved = await _drafts.read(_draftName);
    if (mounted && _text.text.isEmpty) setState(() => _text.text = saved);
  }

  Future<void> _review() async {
    FocusScope.of(context).unfocus();
    final isSaved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => NotesPage(
          text: _text.text,
          isReportOnly: _isReportOnly,
          dayWithoutDate: nightDay(ref),
        ),
      ),
    );
    if (isSaved != true || !mounted) return;
    setState(_text.clear);
    await _drafts.write(_draftName, '');
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final texts = context.texts;
    final help = TextStyle(fontSize: 13, color: context.look.muted);
    return Panel(
      children: [
        TextField(
          key: const Key('notes'),
          controller: _text,
          minLines: 7,
          maxLines: 16,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            hintText: texts.notesHint,
            alignLabelWithHint: true,
          ),
          onChanged: (text) {
            setState(() {});
            unawaited(_drafts.write(_draftName, text));
          },
        ),
        const SizedBox(height: 8),
        Text(texts.notesHelp, style: help),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(texts.oldNotes),
          subtitle: Text(texts.oldNotesHelp, style: help),
          value: _isReportOnly,
          onChanged: (value) => setState(() => _isReportOnly = value),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _text.text.trim().isEmpty ? null : _review,
          child: Text(texts.review),
        ),
      ],
    );
  }
}
