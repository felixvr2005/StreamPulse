import 'dart:convert';
import 'package:web/web.dart' as web;
import 'auth_lockout_storage.dart';

const String _storageKey = 'streampulse_auth_lockout_v1';

AuthLockoutRecord loadLockoutRecord() {
  try {
    final raw = web.window.localStorage.getItem(_storageKey);
    if (raw == null || raw.isEmpty) return const AuthLockoutRecord();
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final attempts = (map['failedAttempts'] as num?)?.toInt() ?? 0;
    final lockedMs = (map['lockedUntilMs'] as num?)?.toInt();
    return AuthLockoutRecord(
      failedAttempts: attempts,
      lockedUntil: lockedMs != null
          ? DateTime.fromMillisecondsSinceEpoch(lockedMs)
          : null,
    );
  } catch (_) {
    return const AuthLockoutRecord();
  }
}

void saveLockoutRecord(int failedAttempts, DateTime? lockedUntil) {
  try {
    web.window.localStorage.setItem(
      _storageKey,
      jsonEncode({
        'failedAttempts': failedAttempts,
        'lockedUntilMs': lockedUntil?.millisecondsSinceEpoch,
      }),
    );
  } catch (_) {}
}

void clearLockoutRecord() {
  try {
    web.window.localStorage.removeItem(_storageKey);
  } catch (_) {}
}
