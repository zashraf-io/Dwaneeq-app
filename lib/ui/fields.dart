import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'format.dart';
import 'panels.dart';

/// Accepts digits of any keyboard and one decimal point.
class NumberFormatter extends TextInputFormatter {
  const NumberFormatter({this.allowsMinus = false});

  final bool allowsMinus;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Each character is replaced by one character, so the cursor stays right.
    final text = westernDigits(newValue.text).replaceAll(',', '.');
    final pattern = allowsMinus ? r'^-?\d*\.?\d*$' : r'^\d*\.?\d*$';
    return RegExp(pattern).hasMatch(text)
        ? newValue.copyWith(text: text)
        : oldValue;
  }
}

class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.label,
    required this.onChanged,
    this.initialValue = '',
    this.suffix,
    this.error,
    this.isLarge = false,
    this.autofocus = false,
    this.allowsMinus = false,
  });

  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? suffix;
  final String? error;
  final bool isLarge;
  final bool autofocus;
  final bool allowsMinus;

  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: initialValue,
    onChanged: onChanged,
    autofocus: autofocus,
    keyboardType: TextInputType.numberWithOptions(
      decimal: true,
      signed: allowsMinus,
    ),
    inputFormatters: [NumberFormatter(allowsMinus: allowsMinus)],
    textDirection: TextDirection.ltr,
    textAlign: context.isArabic ? TextAlign.right : TextAlign.left,
    style: isLarge
        ? Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600)
        : null,
    decoration: InputDecoration(
      labelText: label,
      suffixText: suffix,
      errorText: error,
    ),
  );
}

/// A title above its content, with an optional error.
class Labelled extends StatelessWidget {
  const Labelled({
    super.key,
    required this.label,
    required this.child,
    this.error,
  });

  final String label;
  final Widget child;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        child,
        if (error != null)
          Text(
            error!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
      ],
    );
  }
}

/// Buttons of which one can be chosen.
class Choices<T> extends StatelessWidget {
  const Choices({
    super.key,
    required this.items,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
    this.onCleared,
    this.fillOf,
    this.newLabel,
    this.onNew,
  });

  final Iterable<T> items;
  final String Function(T item) labelOf;
  final T? selected;
  final ValueChanged<T> onSelected;

  /// Lets a second tap remove the choice.
  final VoidCallback? onCleared;

  /// The colour of an item when it is chosen. Null is the theme's.
  final Color? Function(T item)? fillOf;

  final String? newLabel;

  /// Adds a button at the end for something that is not in the list.
  final VoidCallback? onNew;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final item in items)
        ChoiceButton(
          label: labelOf(item),
          isChosen: item == selected,
          fill: fillOf?.call(item),
          onTap: () => item == selected ? onCleared?.call() : onSelected(item),
        ),
      if (onNew != null)
        ChoiceButton(
          icon: Icons.add,
          label: newLabel ?? context.texts.newItem,
          isChosen: false,
          onTap: onNew,
        ),
    ],
  );
}

Future<CalendarDate?> pickDate(
  BuildContext context, {
  required CalendarDate shown,
  required CalendarDate last,
  CalendarDate? first,
}) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: DateTime(shown.year, shown.month, shown.day),
    firstDate: first == null
        ? DateTime(2000)
        : DateTime(first.year, first.month, first.day),
    lastDate: DateTime(last.year, last.month, last.day),
  );
  return picked == null ? null : CalendarDate.fromLocal(picked);
}

/// Asks for a name and shows similar ones, so nothing is created twice.
/// Returns an id from [existing], or the id that [create] gives.
Future<String?> askForName(
  BuildContext context, {
  required String title,
  required List<({String id, String name})> existing,
  required Future<String> Function(String name) create,
}) => showDialog<String>(
  context: context,
  builder: (context) =>
      _NameDialog(title: title, existing: existing, save: create),
);

/// Asks for another name instead of [name].
Future<void> askToRename(
  BuildContext context, {
  required String name,
  required Future<void> Function(String name) rename,
}) => showDialog<String>(
  context: context,
  builder: (context) => _NameDialog(
    title: context.texts.rename,
    name: name,
    existing: const [],
    save: (name) async {
      await rename(name);
      return name;
    },
  ),
);

class _NameDialog extends StatefulWidget {
  const _NameDialog({
    required this.title,
    required this.existing,
    required this.save,
    this.name,
  });

  final String title;
  final List<({String id, String name})> existing;
  final Future<String> Function(String name) save;

  /// The present name of something that is renamed.
  final String? name;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late String _name = widget.name ?? '';
  String? _error;
  bool _isBusy = false;

  Future<void> _save() async {
    if (_isBusy) return;
    _isBusy = true;
    final texts = context.texts;
    try {
      final id = await widget.save(_name);
      if (mounted) Navigator.pop(context, id);
    } on ActionRefused catch (refused) {
      // An equal name is simply chosen.
      final existing = refused.existingId;
      final isShown = widget.existing.any((item) => item.id == existing);
      if (!mounted) return;
      if (isShown) {
        Navigator.pop(context, existing);
      } else {
        setState(
          () => _error = refused.problem == ActionProblem.nameEmpty
              ? texts.problemName
              : texts.problemNameTaken,
        );
      }
    } finally {
      _isBusy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final matches = similar(_name, widget.existing, (item) => item.name);
    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            initialValue: _name,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: context.texts.name,
              errorText: _error,
            ),
            onChanged: (text) => setState(() {
              _name = text;
              _error = null;
            }),
            onFieldSubmitted: (_) => _save(),
          ),
          if (matches.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(context.texts.alreadyThere),
            Wrap(
              spacing: 8,
              children: [
                for (final item in matches.take(6))
                  ChoiceButton(
                    label: item.name,
                    isChosen: false,
                    onTap: () => Navigator.pop(context, item.id),
                  ),
              ],
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.texts.cancel),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(
            widget.name == null ? context.texts.create : context.texts.save,
          ),
        ),
      ],
    );
  }
}

/// Asks for an amount above zero in the currency of [initial].
Future<Money?> askForAmount(
  BuildContext context, {
  required String title,
  required Money initial,
}) => showDialog<Money>(
  context: context,
  builder: (_) => _AmountDialog(title: title, initial: initial),
);

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({required this.title, required this.initial});

  final String title;
  final Money initial;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  String _text = '';
  bool _isWrong = false;

  void _finish() {
    try {
      final money = Money.parse(
        westernDigits(_text).trim(),
        widget.initial.currency,
      );
      if (money.isPositive) return Navigator.pop(context, money);
    } on FormatException {
      // Shown below.
    }
    setState(() => _isWrong = true);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: NumberField(
      key: const Key('askedAmount'),
      label: context.texts.amount,
      suffix: currencySymbol(context, widget.initial.currency),
      error: _isWrong ? context.texts.problemAmount : null,
      autofocus: true,
      onChanged: (text) => _text = text,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.texts.cancel),
      ),
      FilledButton(onPressed: _finish, child: Text(context.texts.save)),
    ],
  );
}
