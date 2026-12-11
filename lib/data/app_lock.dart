import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// The phone's own lock: fingerprint, face, or its PIN, pattern or password.
abstract class DeviceLock {
  /// Whether the phone has any of them set up.
  Future<bool> canUse();

  /// Asks the user. True if they passed.
  Future<bool> unlock(String reason);
}

/// Null where the app cannot be locked, such as on Windows.
final deviceLockProvider = Provider<DeviceLock?>((ref) => null);

class AndroidDeviceLock implements DeviceLock {
  final _auth = LocalAuthentication();

  @override
  Future<bool> canUse() async {
    try {
      return await _auth.isDeviceSupported();
    } on Exception {
      return false;
    }
  }

  @override
  Future<bool> unlock(String reason) async {
    try {
      // Not only the fingerprint: the phone's PIN works too, so a hurt
      // finger never locks the user out.
      return await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException catch (problem) {
      // With no lock set up on the phone, there is nothing to ask for.
      return problem.code == LocalAuthExceptionCode.noCredentialsSet;
    } on Exception {
      return false;
    }
  }
}

/// Where this device keeps whether the app is locked. Null keeps it in memory.
final appLockFileProvider = Provider<File?>((ref) => null);

/// Whether the app asks for the phone's lock when it opens. Belongs to the
/// device, so it is not synced.
final appLockProvider = NotifierProvider<AppLockSetting, bool>(
  AppLockSetting.new,
);

class AppLockSetting extends Notifier<bool> {
  @override
  bool build() {
    final file = ref.watch(appLockFileProvider);
    if (file == null || !file.existsSync()) return false;
    try {
      final saved = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      return saved['on'] == true;
    } catch (_) {
      // A damaged file must not stop the app. Asking is the safer side.
      return true;
    }
  }

  void set(bool isOn) {
    state = isOn;
    ref.read(appLockFileProvider)?.writeAsStringSync(jsonEncode({'on': isOn}));
  }
}

/// How long the app may be in the background before it asks again. Short
/// trips, such as choosing a file or signing in, do not lock it.
const lockAfter = Duration(minutes: 1);

/// What the lock remembers for as long as the app runs. `main` makes one, so
/// it is kept when the account changes and the app below is built again.
class LockMemory {
  bool isUnlocked = false;

  /// When the app went to the background, while it is there.
  DateTime? leftAt;
}

final lockMemoryProvider = Provider<LockMemory>((ref) => LockMemory());
