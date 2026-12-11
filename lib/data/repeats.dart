import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ledger.dart';

final shortcutsProvider = StreamProvider<List<Shortcut>>(
  (ref) => ref.watch(actionsProvider).read.shortcuts.watch(),
);

final wishesProvider = StreamProvider<List<Wish>>(
  (ref) => ref.watch(actionsProvider).read.wishes.watch(),
);

/// The suggestions that the user said no to.
final declinedProvider = FutureProvider<Set<String>>(
  (ref) => ref.watch(actionsProvider).shortcuts.declined(),
);
