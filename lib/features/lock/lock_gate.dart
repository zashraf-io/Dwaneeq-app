import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_lock.dart';
import '../../data/ledger.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';

/// Covers the app until the phone's lock is passed: when the app opens, and
/// when it comes back after [lockAfter] in the background. What is under it
/// keeps its state, but is not shown.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate>
    with WidgetsBindingObserver {
  var _isAsking = false;

  DeviceLock? get _lock => ref.read(deviceLockProvider);
  LockMemory get _memory => ref.read(lockMemoryProvider);

  bool _isLockedWhen(bool isOn) => _lock != null && isOn && !_memory.isUnlocked;

  bool get _isLocked => _isLockedWhen(ref.read(appLockProvider));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isLocked) _ask();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The phone's own prompt makes the app only inactive, never hidden.
    if (_isAsking) return;
    final now = ref.read(clockProvider)();
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _memory.leftAt ??= now;
      case AppLifecycleState.resumed:
        final left = _memory.leftAt;
        _memory.leftAt = null;
        if (left != null && now.difference(left) >= lockAfter) {
          setState(() => _memory.isUnlocked = false);
          if (_isLocked) _ask();
        }
      case _:
    }
  }

  Future<void> _ask() async {
    final lock = _lock;
    if (_isAsking || lock == null) return;
    _isAsking = true;
    final reason = context.texts.lockReason;
    try {
      // Turned on, then the phone's lock removed: nothing can be asked.
      final isOpen = !await lock.canUse() || await lock.unlock(reason);
      if (isOpen && mounted) setState(() => _memory.isUnlocked = true);
    } finally {
      _isAsking = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLocked = _isLockedWhen(ref.watch(appLockProvider));
    return Stack(
      fit: StackFit.expand,
      children: [
        Visibility(
          visible: !isLocked,
          maintainState: true,
          child: widget.child,
        ),
        if (isLocked) _LockScreen(onUnlock: _ask),
      ],
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/logo.png', width: 72, height: 72),
                const SizedBox(height: 16),
                Text(
                  texts.lockedTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  icon: const Icon(Icons.fingerprint),
                  label: Text(texts.unlock),
                  onPressed: onUnlock,
                ),
                const SizedBox(height: 8),
                Text(
                  texts.lockHelpShort,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.look.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
