import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/sync/data/security/secure_sync_channel.dart';

void main() {
  late SecureSyncChannel channel;

  setUp(() {
    channel = SecureSyncChannel();
  });

  group('SecureSyncChannel - ECDH Ephemeral Key Exchange', () {
    test('generates ephemeral keypairs with non-empty public and private keys', () async {
      // Act
      final keyPair = await SecureSyncChannel.generateEphemeralKeyPair();

      // Assert
      expect(keyPair.publicKey.rawBytes.isNotEmpty, isTrue);
      expect(keyPair.privateKey.rawBytes.isNotEmpty, isTrue);
    });

    test('computes identical shared secret on both peers (Alice and Bob)', () async {
      // Arrange
      final aliceKeys = await SecureSyncChannel.generateEphemeralKeyPair();
      final bobKeys = await SecureSyncChannel.generateEphemeralKeyPair();

      // Act: Alice computes secret with Bob's public key; Bob with Alice's public key
      final aliceSharedSecret = SecureSyncChannel.computeSharedSecret(
        privateKey: aliceKeys.privateKey,
        peerPublicKey: bobKeys.publicKey,
      );
      final bobSharedSecret = SecureSyncChannel.computeSharedSecret(
        privateKey: bobKeys.privateKey,
        peerPublicKey: aliceKeys.publicKey,
      );

      // Assert
      expect(aliceSharedSecret.isNotEmpty, isTrue);
      expect(aliceSharedSecret, equals(bobSharedSecret));
    });

    test('different keypairs produce distinct shared secrets (forward secrecy)', () async {
      // Arrange
      final aliceKeys = await SecureSyncChannel.generateEphemeralKeyPair();
      final bobKeys = await SecureSyncChannel.generateEphemeralKeyPair();
      final charlieKeys = await SecureSyncChannel.generateEphemeralKeyPair();

      // Act
      final aliceBobSecret = SecureSyncChannel.computeSharedSecret(
        privateKey: aliceKeys.privateKey,
        peerPublicKey: bobKeys.publicKey,
      );
      final aliceCharlieSecret = SecureSyncChannel.computeSharedSecret(
        privateKey: aliceKeys.privateKey,
        peerPublicKey: charlieKeys.publicKey,
      );

      // Assert
      expect(aliceBobSecret, isNot(equals(aliceCharlieSecret)));
    });
  });

  group('SecureSyncChannel - HKDF-SHA256 Session Key Derivation', () {
    test('derives identical 32-byte session key given identical inputs', () {
      // Arrange
      final secret = Uint8List.fromList(List<int>.generate(32, (i) => i * 3));
      final salt = Uint8List.fromList(List<int>.generate(16, (i) => i * 7));
      const info = 'StreamPulse-SecureSync-v1';

      // Act
      final key1 = SecureSyncChannel.deriveSessionKey(
        sharedSecret: secret,
        salt: salt,
        info: info,
        length: 32,
      );
      final key2 = SecureSyncChannel.deriveSessionKey(
        sharedSecret: secret,
        salt: salt,
        info: info,
        length: 32,
      );

      // Assert
      expect(key1.length, 32);
      expect(key1, equals(key2));
    });

    test('different salt produces completely distinct session keys', () {
      // Arrange
      final secret = Uint8List.fromList(List<int>.generate(32, (i) => i * 2));
      final saltA = Uint8List.fromList(List<int>.generate(16, (i) => 1));
      final saltB = Uint8List.fromList(List<int>.generate(16, (i) => 2));

      // Act
      final keyA = SecureSyncChannel.deriveSessionKey(
        sharedSecret: secret,
        salt: saltA,
      );
      final keyB = SecureSyncChannel.deriveSessionKey(
        sharedSecret: secret,
        salt: saltB,
      );

      // Assert
      expect(keyA, isNot(equals(keyB)));
    });

    test('different info context produces completely distinct session keys', () {
      // Arrange
      final secret = Uint8List.fromList(List<int>.generate(32, (i) => i + 5));

      // Act
      final keyA = SecureSyncChannel.deriveSessionKey(
        sharedSecret: secret,
        info: 'StreamPulse-Channel-A',
      );
      final keyB = SecureSyncChannel.deriveSessionKey(
        sharedSecret: secret,
        info: 'StreamPulse-Channel-B',
      );

      // Assert
      expect(keyA, isNot(equals(keyB)));
    });
  });

  group('SecureSyncChannel - Authenticated Frames & Anti-Replay', () {
    final testKey = Uint8List.fromList(List<int>.generate(32, (i) => i + 1));

    test('encrypts and decrypts payload successfully', () {
      // Arrange
      const payload = '{"type":"playbackUpdate","position":1200}';

      // Act
      final frame = channel.encryptFrame(
        plaintext: payload,
        sessionKey: testKey,
        sequenceNumber: 1,
        epoch: 1,
      );
      final decrypted = channel.decryptFrame(
        frame: frame,
        sessionKey: testKey,
        expectedEpoch: 1,
      );

      // Assert
      expect(frame.sequenceNumber, 1);
      expect(frame.epoch, 1);
      expect(frame.ciphertext.isNotEmpty, isTrue);
      expect(decrypted, equals(payload));
    });

    test('processes monotonically increasing sequence numbers', () {
      // Arrange
      final frame1 = channel.encryptFrame(
        plaintext: 'msg-1',
        sessionKey: testKey,
        sequenceNumber: 1,
      );
      final frame2 = channel.encryptFrame(
        plaintext: 'msg-2',
        sessionKey: testKey,
        sequenceNumber: 2,
      );

      // Act & Assert
      expect(channel.processIncomingFrame(frame1), 'msg-1');
      expect(channel.lastProcessedSequence, 1);
      expect(channel.processIncomingFrame(frame2), 'msg-2');
      expect(channel.lastProcessedSequence, 2);
    });

    test('throws ReplayAttackException on duplicate sequence number', () {
      // Arrange
      final frame1 = channel.encryptFrame(
        plaintext: 'msg-1',
        sessionKey: testKey,
        sequenceNumber: 1,
      );

      // Act: process sequence 1
      channel.processIncomingFrame(frame1);

      // Assert: replaying sequence 1 throws ReplayAttackException
      expect(
        () => channel.processIncomingFrame(frame1),
        throwsA(isA<ReplayAttackException>()),
      );
    });

    test('throws ReplayAttackException on smaller out-of-order sequence number', () {
      // Arrange
      final frame3 = channel.encryptFrame(
        plaintext: 'msg-3',
        sessionKey: testKey,
        sequenceNumber: 3,
      );
      final frame2 = channel.encryptFrame(
        plaintext: 'msg-2',
        sessionKey: testKey,
        sequenceNumber: 2,
      );

      // Act: process sequence 3 first
      channel.processIncomingFrame(frame3);

      // Assert: older sequence 2 throws ReplayAttackException
      expect(
        () => channel.processIncomingFrame(frame2),
        throwsA(isA<ReplayAttackException>()),
      );
    });

    test('throws FrameTamperedException when ciphertext is modified', () {
      // Arrange
      final frame = channel.encryptFrame(
        plaintext: 'secure-data',
        sessionKey: testKey,
        sequenceNumber: 1,
      );

      // Tamper ciphertext
      final tamperedCiphertext = Uint8List.fromList(frame.ciphertext);
      tamperedCiphertext[0] ^= 0xFF;

      final corruptedFrame = SyncSecureFrame(
        sequenceNumber: frame.sequenceNumber,
        epoch: frame.epoch,
        iv: frame.iv,
        ciphertext: tamperedCiphertext,
        authTag: frame.authTag,
      );

      // Act & Assert
      expect(
        () => channel.processIncomingFrame(corruptedFrame),
        throwsA(isA<FrameTamperedException>()),
      );
    });
  });

  group('SecureSyncChannel - Rekeying with Epoch & 5s Grace Window', () {
    final keyEpoch1 = Uint8List.fromList(List<int>.generate(32, (i) => i + 1));
    final keyEpoch2 = Uint8List.fromList(List<int>.generate(32, (i) => i + 50));

    test('accepts frames from previous epoch within 5-second grace window', () {
      // Arrange
      final t0 = DateTime.utc(2026, 11, 22, 16, 0, 0);
      final frameEpoch1 = channel.encryptFrame(
        plaintext: 'epoch1-msg',
        sessionKey: keyEpoch1,
        sequenceNumber: 1,
        epoch: 1,
      );

      // Act: rekey to epoch 2 at t0
      channel.rekey(
        newSessionKey: keyEpoch2,
        newEpoch: 2,
        rekeyTimestamp: t0,
      );

      // Process epoch 1 frame at t0 + 3 seconds (within 5s grace window)
      final insideGrace = t0.add(const Duration(seconds: 3));
      final result = channel.processIncomingFrame(
        frameEpoch1,
        nowUtc: insideGrace,
      );

      // Assert
      expect(result, equals('epoch1-msg'));
    });

    test('accepts frames with new epoch immediately during grace window', () {
      // Arrange
      final t0 = DateTime.utc(2026, 11, 22, 16, 0, 0);
      channel.rekey(
        newSessionKey: keyEpoch2,
        newEpoch: 2,
        rekeyTimestamp: t0,
      );

      final frameEpoch2 = channel.encryptFrame(
        plaintext: 'epoch2-msg',
        sessionKey: keyEpoch2,
        sequenceNumber: 1,
        epoch: 2,
      );

      // Act
      final result = channel.processIncomingFrame(
        frameEpoch2,
        nowUtc: t0.add(const Duration(seconds: 2)),
      );

      // Assert
      expect(result, equals('epoch2-msg'));
    });

    test('rejects frames from previous epoch after 5-second grace window expires', () {
      // Arrange
      final t0 = DateTime.utc(2026, 11, 22, 16, 0, 0);
      channel.rekey(
        newSessionKey: keyEpoch2,
        newEpoch: 2,
        rekeyTimestamp: t0,
      );

      final frameEpoch1 = channel.encryptFrame(
        plaintext: 'late-epoch1-msg',
        sessionKey: keyEpoch1,
        sequenceNumber: 1,
        epoch: 1,
      );

      // Act & Assert: at t0 + 6 seconds (grace window expired)
      final pastGrace = t0.add(const Duration(seconds: 6));
      expect(
        () => channel.processIncomingFrame(frameEpoch1, nowUtc: pastGrace),
        throwsA(isA<EpochExpiredException>()),
      );
    });
  });

  group('SecureSyncChannel - Pairing Token Validation & Expiration', () {
    final baseTime = DateTime.utc(2026, 11, 22, 18, 0, 0);

    test('validates correct and active pairing token before expiration', () {
      // Arrange
      final token = PairingToken(
        token: 'SYNC-PAIR-458129',
        deviceId: 'device-apple-tv',
        expiresAt: baseTime.add(const Duration(minutes: 5)),
      );

      // Act
      final isValid = channel.validatePairingToken(
        token: token,
        providedTokenString: 'SYNC-PAIR-458129',
        nowUtc: baseTime.add(const Duration(minutes: 1)),
      );

      // Assert
      expect(isValid, isTrue);
    });

    test('throws PairingExpiredException when token has passed expiration time', () {
      // Arrange
      final token = PairingToken(
        token: 'SYNC-PAIR-458129',
        deviceId: 'device-apple-tv',
        expiresAt: baseTime.add(const Duration(minutes: 5)),
      );

      // Act & Assert: 1 second after expiration
      final expiredTime = baseTime.add(const Duration(minutes: 5, seconds: 1));
      expect(
        () => channel.validatePairingToken(
          token: token,
          providedTokenString: 'SYNC-PAIR-458129',
          nowUtc: expiredTime,
        ),
        throwsA(isA<PairingExpiredException>()),
      );
    });

    test('throws InvalidPairingTokenException when token string is incorrect', () {
      // Arrange
      final token = PairingToken(
        token: 'SYNC-PAIR-458129',
        deviceId: 'device-apple-tv',
        expiresAt: baseTime.add(const Duration(minutes: 5)),
      );

      // Act & Assert
      expect(
        () => channel.validatePairingToken(
          token: token,
          providedTokenString: 'SYNC-PAIR-WRONG99',
          nowUtc: baseTime,
        ),
        throwsA(isA<InvalidPairingTokenException>()),
      );
    });
  });
}
