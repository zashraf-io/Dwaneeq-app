import 'dart:async';
import 'dart:math';

import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'account.dart';

typedef SyncWork = ({bool isRunning, ServerException? problem});

/// Runs sync without being asked: soon after a save, every few minutes while
/// the app is open, and again after a failure.
final syncProvider = NotifierProvider<Sync, SyncWork>(Sync.new);

final syncStatusProvider = StreamProvider<SyncStatus?>((ref) {
  final database = ref.watch(accountKeeperProvider)?.database;
  return database == null ? Stream.value(null) : SyncEngine.watch(database);
});

class Sync extends Notifier<SyncWork> {
  static const _afterSave = Duration(seconds: 3);
  static const _whileOpen = Duration(minutes: 5);
  static const _firstRetry = Duration(seconds: 15);
  static const _lastRetry = Duration(minutes: 10);

  SyncEngine? _engine;
  Timer? _next;
  var _retry = _firstRetry;

  @override
  SyncWork build() {
    _engine = ref.watch(accountKeeperProvider)?.engine;
    if (_engine != null) {
      var waiting = 0;
      ref.listen(syncStatusProvider, (_, status) {
        final now = status.value?.waiting ?? 0;
        if (now > waiting) _runIn(_afterSave);
        waiting = now;
      });
      final regular = Timer.periodic(_whileOpen, (_) {
        final state = WidgetsBinding.instance.lifecycleState;
        if (state == null || state != AppLifecycleState.paused) run();
      });
      ref.onDispose(() {
        regular.cancel();
        _next?.cancel();
      });
    }
    return (isRunning: false, problem: null);
  }

  void _runIn(Duration delay) {
    _next?.cancel();
    _next = Timer(delay, run);
  }

  /// Does nothing without an account.
  Future<void> run() async {
    final engine = _engine;
    if (engine == null || state.isRunning) return;
    _next?.cancel();
    state = (isRunning: true, problem: state.problem);
    ServerException? problem;
    try {
      await engine.run();
      _retry = _firstRetry;
    } on ServerException catch (error) {
      problem = error;
    } catch (_) {
      // The database was closed, because the user signed out meanwhile.
      if (ref.mounted) rethrow;
    }
    if (!ref.mounted) return;
    state = (isRunning: false, problem: problem);
    if (problem?.problem == ServerProblem.unreachable) {
      _runIn(_retry);
      _retry = Duration(
        seconds: min(_retry.inSeconds * 2, _lastRetry.inSeconds),
      );
    } else if (problem == null) {
      // Something was saved at the end of the run.
      final status = ref.read(syncStatusProvider).value;
      if ((status?.waiting ?? 0) > 0) _runIn(_afterSave);
    }
  }

  Future<void> retryRefused() async {
    await _engine?.retryRefused();
    await run();
  }

  Future<void> dropRefused() async {
    await _engine?.dropRefused();
    await run();
  }
}
