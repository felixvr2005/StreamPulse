import 'auth_lockout_storage.dart';

int _memFailedAttempts = 0;
DateTime? _memLockedUntil;

AuthLockoutRecord loadLockoutRecord() {
  return AuthLockoutRecord(
    failedAttempts: _memFailedAttempts,
    lockedUntil: _memLockedUntil,
  );
}

void saveLockoutRecord(int failedAttempts, DateTime? lockedUntil) {
  _memFailedAttempts = failedAttempts;
  _memLockedUntil = lockedUntil;
}

void clearLockoutRecord() {
  _memFailedAttempts = 0;
  _memLockedUntil = null;
}
