import 'auth_lockout_storage_stub.dart'
    if (dart.library.js_interop) 'auth_lockout_storage_web.dart' as impl;

class AuthLockoutRecord {
  final int failedAttempts;
  final DateTime? lockedUntil;

  const AuthLockoutRecord({
    this.failedAttempts = 0,
    this.lockedUntil,
  });
}

abstract class AuthLockoutStorage {
  static AuthLockoutRecord load() => impl.loadLockoutRecord();
  static void save(int failedAttempts, DateTime? lockedUntil) =>
      impl.saveLockoutRecord(failedAttempts, lockedUntil);
  static void clear() => impl.clearLockoutRecord();
}
