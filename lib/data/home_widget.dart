import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ledger.dart';
import 'repeats.dart';

/// Null where there is no home-screen widget.
final homeWidgetProvider = Provider<HomeWidget?>((ref) => null);

/// The widget on Android's home screen, which is in `ShortcutsWidget.kt`.
class HomeWidget {
  HomeWidget() {
    _channel.setMethodCallHandler((_) async => onTapped?.call());
  }

  static const _channel = MethodChannel('app.dwaneeq/widget');

  /// Called while the app is open. [takeTapped] then says what was tapped.
  void Function()? onTapped;

  /// The shortcut's id, or other text for a new entry. Null if nothing was.
  Future<String?> takeTapped() => _channel.invokeMethod('takeTapped');

  Future<void> show(List<({String id, String label})> shortcuts) =>
      _channel.invokeMethod('show', {
        'ids': [for (final shortcut in shortcuts) shortcut.id],
        'labels': [for (final shortcut in shortcuts) shortcut.label],
      });
}

/// Keeps the widget's four buttons the same as the app's first shortcuts.
final homeWidgetContentProvider = Provider<void>((ref) {
  final widget = ref.watch(homeWidgetProvider);
  final shortcuts = ref.watch(shortcutsProvider).value;
  if (widget == null || shortcuts == null) return;
  final shown = orderShortcuts(
    shortcuts,
    ref.watch(ledgerProvider)?.entries ?? const [],
    now: ref.read(clockProvider)(),
  ).take(4);
  widget.show([
    for (final shortcut in shown)
      (
        id: shortcut.id,
        label:
            '${shortcut.label}\n${shortcut.amount.toDecimalString().replaceFirst(RegExp(r'\.0+$'), '')}',
      ),
  ]);
});
