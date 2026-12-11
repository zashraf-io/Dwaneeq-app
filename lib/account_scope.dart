import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart' hide Actions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'app.dart';
import 'data/account.dart';
import 'data/ledger.dart';

/// Gives the app the open database. With another account everything starts
/// again, so nothing of the previous one can stay on the screen.
class AccountScope extends StatelessWidget {
  const AccountScope({
    super.key,
    required this.keeper,
    required this.child,
    this.overrides = const [],
  });

  final AccountKeeper keeper;
  final List<Override> overrides;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: keeper,
    builder: (context, _) {
      if (keeper.failure case final failure?) return OpenFailedApp(failure);
      final database = keeper.database;
      if (database == null) {
        // There is no app around it to give a direction.
        return const Directionality(
          textDirection: TextDirection.ltr,
          child: ColoredBox(
            color: Colors.black,
            child: Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
        );
      }
      return ProviderScope(
        key: ValueKey(keeper.generation),
        overrides: [
          accountKeeperProvider.overrideWithValue(keeper),
          actionsProvider.overrideWithValue(Actions(database)),
          ...overrides,
        ],
        child: child,
      );
    },
  );
}
