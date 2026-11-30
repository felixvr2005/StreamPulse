import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:pointycastle/export.dart';

/// Exception thrown when a duplicate or out-of-order sequence number is detected.
class ReplayAttackException implements Exception {
  final String message;
  final int sequenceNumber;
  final int lastSeenSequence;

  const ReplayAttackException(
    this.message, {
    required this.sequenceNumber,
    required this.lastSeenSequence,
  });

  @override
  String toString() =>
      'ReplayAttackException: $message (seq: $sequenceNumber, lastSeen: $lastSeenSequence)';
}

/// Exception thrown when a frame belongs to an expired epoch beyond grace window.
class EpochExpiredException implements Exception {
  final String message;
  final int frameEpoch;
  final int activeEpoch;

  const EpochExpiredException(
    this.message, {
    required this.frameEpoch,
    required this.activeEpoch,
  });

  @override
  String toString() =>
      'EpochExpiredException: $message (frameEpoch: $frameEpoch, active: $activeEpoch)';
}

/// Exception thrown when a pairing token has expired.
class PairingExpiredException implements Exception {
  final String message;
  const PairingExpiredException(this.message);

  @override
  String toString() => 'PairingExpiredException: $message';
}

/// Exception thrown when a pairing token does not match.
class InvalidPairingTokenException implements Exception {
  final String message;
  const InvalidPairingTokenException(this.message);

  @override
  String toString() => 'InvalidPairingTokenException: $message';
}

/// Exception thrown when ciphertext or authentication tag validation fails.
class FrameTamperedException implements Exception {
  final String message;
  const FrameTamperedException(this.message);

  @override
  String toString() => 'FrameTamperedException: $message';
}

/// Represents an ECDH public key.
class SyncPublicKey {
  final Uint8List rawBytes;
  const SyncPublicKey(this.rawBytes);
}

/// Represents an ECDH private key.
class SyncPrivateKey {
  final Uint8List rawBytes;
  const SyncPrivateKey(this.rawBytes);
}

/// Represents an ephemeral ECDH keypair.
class SyncKeyPair {
  final SyncPublicKey publicKey;
  final SyncPrivateKey privateKey;

  const SyncKeyPair({
    required this.publicKey,
    required this.privateKey,
  });
}

/// Represents an authenticated, encrypted frame transmitted across peers.
class SyncSecureFrame {
  final int sequenceNumber;
  final int epoch;
  final Uint8List iv;
  final Uint8List ciphertext;
  final Uint8List authTag;

  const SyncSecureFrame({
    required this.sequenceNumber,
    this.epoch = 1,
    required this.iv,
    required this.ciphertext,
    required this.authTag,
  });
}

/// Pairing token with metadata and expiration.
class PairingToken {
  final String token;
  final String deviceId;
  final DateTime expiresAt;

  const PairingToken({
    required this.token,
    required this.deviceId,
    required this.expiresAt,
  });

  bool isExpired({DateTime? nowUtc}) {
    final now = nowUtc ?? DateTime.now().toUtc();
    return now.isAfter(expiresAt);
  }
}

/// Cryptographically secure synchronization channel.
class SecureSyncChannel {
  static const Duration rekeyGraceWindow = Duration(seconds: 5);

  int _currentEpoch = 1;
  int _lastProcessedSequence = 0;
  Uint8List? _activeSessionKey;
  Uint8List? _previousSessionKey;
  DateTime? _rekeyTimestamp;

  int get currentEpoch => _currentEpoch;
  int get lastProcessedSequence => _lastProcessedSequence;

  static Uint8List _bigIntToBytes(BigInt number, [int length = 32]) {
    var hex = number.toRadixString(16);
    if (hex.length % 2 != 0) hex = '0$hex';
    while (hex.length < length * 2) {
      hex = '00$hex';
    }
    if (hex.length > length * 2) {
      hex = hex.substring(hex.length - length * 2);
    }
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return bytes;
  }

  static BigInt _bytesToBigInt(Uint8List bytes) {
    var result = BigInt.zero;
    for (final byte in bytes) {
      result = (result << 8) | BigInt.from(byte);
    }
    return result;
  }

  /// Generates an ephemeral ECDH keypair using prime256v1.
  static Future<SyncKeyPair> generateEphemeralKeyPair() async {
    final domainParams = ECDomainParameters('prime256v1');
    final secureRandom = FortunaRandom();
    final seed = Uint8List(32);
    final random = Random.secure();
    for (var i = 0; i < 32; i++) {
      seed[i] = random.nextInt(256);
    }
    secureRandom.seed(KeyParameter(seed));

    final keyGen = ECKeyGenerator();
    keyGen.init(ParametersWithRandom(
      ECKeyGeneratorParameters(domainParams),
      secureRandom,
    ));

    final pair = keyGen.generateKeyPair();
    final pub = pair.publicKey as ECPublicKey;
    final priv = pair.privateKey as ECPrivateKey;

    final pubBytes = pub.Q!.getEncoded(false);
    final privBytes = _bigIntToBytes(priv.d!, 32);

    return SyncKeyPair(
      publicKey: SyncPublicKey(pubBytes),
      privateKey: SyncPrivateKey(privBytes),
    );
  }

  /// Computes the shared secret using local private key and remote public key.
  static Uint8List computeSharedSecret({
    required SyncPrivateKey privateKey,
    required SyncPublicKey peerPublicKey,
  }) {
    final domainParams = ECDomainParameters('prime256v1');
    final point = domainParams.curve.decodePoint(peerPublicKey.rawBytes);
    final pubKey = ECPublicKey(point, domainParams);

    final d = _bytesToBigInt(privateKey.rawBytes);
    final privKey = ECPrivateKey(d, domainParams);

    final agreement = ECDHBasicAgreement()..init(privKey);
    final secretBigInt = agreement.calculateAgreement(pubKey);

    return _bigIntToBytes(secretBigInt, 32);
  }

  /// Derives symmetric session key using HKDF-SHA256.
  static Uint8List deriveSessionKey({
    required Uint8List sharedSecret,
    Uint8List? salt,
    String info = 'StreamPulse-SecureSync-v1',
    int length = 32,
  }) {
    final effectiveSalt = salt ?? Uint8List(16);
    final infoBytes = Uint8List.fromList(utf8.encode(info));

    final hkdf = HKDFKeyDerivator(SHA256Digest());
    hkdf.init(HkdfParameters(sharedSecret, length, effectiveSalt, infoBytes));

    final derived = Uint8List(length);
    hkdf.deriveKey(null, 0, derived, 0);
    return derived;
  }

  /// Encrypts and authenticates a plaintext message into a [SyncSecureFrame].
  SyncSecureFrame encryptFrame({
    required String plaintext,
    required Uint8List sessionKey,
    required int sequenceNumber,
    int epoch = 1,
  }) {
    _activeSessionKey = sessionKey;

    final random = Random.secure();
    final iv = Uint8List(12);
    for (var i = 0; i < 12; i++) {
      iv[i] = random.nextInt(256);
    }

    final gcm = GCMBlockCipher(AESEngine());
    gcm.init(
      true,
      AEADParameters(KeyParameter(sessionKey), 128, iv, Uint8List(0)),
    );

    final plaintextBytes = Uint8List.fromList(utf8.encode(plaintext));
    final processed = gcm.process(plaintextBytes);

    final ciphertext = processed.sublist(0, processed.length - 16);
    final authTag = processed.sublist(processed.length - 16);

    return SyncSecureFrame(
      sequenceNumber: sequenceNumber,
      epoch: epoch,
      iv: iv,
      ciphertext: ciphertext,
      authTag: authTag,
    );
  }

  /// Decrypts a [SyncSecureFrame] using the active session key.
  String decryptFrame({
    required SyncSecureFrame frame,
    required Uint8List sessionKey,
    int expectedEpoch = 1,
  }) {
    try {
      final gcm = GCMBlockCipher(AESEngine());
      gcm.init(
        false,
        AEADParameters(KeyParameter(sessionKey), 128, frame.iv, Uint8List(0)),
      );

      final combined = Uint8List(frame.ciphertext.length + frame.authTag.length)
        ..setAll(0, frame.ciphertext)
        ..setAll(frame.ciphertext.length, frame.authTag);

      final decrypted = gcm.process(combined);
      return utf8.decode(decrypted);
    } catch (e) {
      throw FrameTamperedException(
        'Frame decryption or auth tag verification failed: $e',
      );
    }
  }

  /// Processes an incoming frame enforcing replay protection and epoch grace window.
  String processIncomingFrame(
    SyncSecureFrame frame, {
    DateTime? nowUtc,
  }) {
    if (frame.sequenceNumber <= _lastProcessedSequence) {
      throw ReplayAttackException(
        'Duplicate or out-of-order sequence number',
        sequenceNumber: frame.sequenceNumber,
        lastSeenSequence: _lastProcessedSequence,
      );
    }

    final key = _resolveKeyForEpoch(frame.epoch, nowUtc: nowUtc);
    final plaintext = decryptFrame(
      frame: frame,
      sessionKey: key,
      expectedEpoch: frame.epoch,
    );

    _lastProcessedSequence = frame.sequenceNumber;
    return plaintext;
  }

  Uint8List _resolveKeyForEpoch(int frameEpoch, {DateTime? nowUtc}) {
    if (frameEpoch == _currentEpoch) {
      return _activeSessionKey ?? Uint8List(32);
    }

    if (frameEpoch < _currentEpoch) {
      final now = nowUtc ?? DateTime.now().toUtc();
      if (_rekeyTimestamp == null ||
          now.isAfter(_rekeyTimestamp!.add(rekeyGraceWindow))) {
        throw EpochExpiredException(
          'Epoch expired beyond grace window',
          frameEpoch: frameEpoch,
          activeEpoch: _currentEpoch,
        );
      }
      return _previousSessionKey ?? _activeSessionKey ?? Uint8List(32);
    }

    return _activeSessionKey ?? Uint8List(32);
  }

  /// Initiates key renewal with a new epoch and establishes the 5s grace window.
  void rekey({
    required Uint8List newSessionKey,
    required int newEpoch,
    DateTime? rekeyTimestamp,
  }) {
    _previousSessionKey = _activeSessionKey;
    _activeSessionKey = newSessionKey;
    _currentEpoch = newEpoch;
    _rekeyTimestamp = rekeyTimestamp ?? DateTime.now().toUtc();
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }

  /// Validates a pairing token against expiration and secret match.
  bool validatePairingToken({
    required PairingToken token,
    required String providedTokenString,
    DateTime? nowUtc,
  }) {
    final now = nowUtc ?? DateTime.now().toUtc();
    if (now.isAfter(token.expiresAt)) {
      throw const PairingExpiredException('Pairing token has expired');
    }
    if (!_constantTimeEquals(token.token, providedTokenString)) {
      throw const InvalidPairingTokenException('Pairing token does not match');
    }
    return true;
  }
}
