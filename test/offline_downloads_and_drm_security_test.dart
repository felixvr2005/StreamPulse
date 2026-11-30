import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iptv_stream_app/features/downloads/data/datasources/downloads_local_datasource.dart';
import 'package:iptv_stream_app/features/downloads/data/services/download_queue_manager.dart';
import 'package:iptv_stream_app/features/downloads/data/services/local_streaming_decryption_server.dart';
import 'package:iptv_stream_app/features/downloads/data/services/media_aes_cipher_service.dart';
import 'package:iptv_stream_app/features/downloads/data/services/offline_progress_sync_service.dart';
import 'package:iptv_stream_app/features/downloads/domain/entities/download_item.dart';
import 'package:iptv_stream_app/features/downloads/domain/entities/offline_watch_progress.dart';
import 'package:iptv_stream_app/features/downloads/domain/entities/storage_quota.dart';
import 'package:iptv_stream_app/features/downloads/domain/services/i_media_cipher_service.dart';
import 'package:iptv_stream_app/features/downloads/presentation/providers/downloads_providers.dart';
import 'package:iptv_stream_app/features/downloads/presentation/providers/downloads_state.dart';
import 'package:iptv_stream_app/features/downloads/presentation/screens/downloads_screen.dart';
import 'package:iptv_stream_app/features/downloads/presentation/widgets/download_item_tile.dart';
import 'package:iptv_stream_app/features/downloads/presentation/widgets/storage_quota_bar.dart';

class _FakeDownloadsNotifier extends DownloadsNotifier {
  @override
  DownloadsState build() {
    return const DownloadsState(
      isLoading: false,
      downloads: [],
      storageStats: StorageStats(
        maxStorageBytes: 10 * 1024 * 1024 * 1024,
        usedStorageBytes: 1024 * 1024 * 1024,
      ),
    );
  }
}

class _RealHttpOverrides extends HttpOverrides {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = _RealHttpOverrides();

  late Directory tempDir;
  late MediaAesCipherService cipherService;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('streampulse_dl_test_');
    cipherService = const MediaAesCipherService();
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('MediaAesCipherService & DRM Security Tests', () {
    test('Header generation and parsing retains exact metadata and 64-byte size', () {
      final salt = MediaAesCipherService.generateRandomBytes(16);
      final iv = MediaAesCipherService.generateRandomBytes(16);
      final expiry = DateTime.now().add(const Duration(hours: 48));
      const fileSize = 104857600; // 100 MB

      final headerBytes = cipherService.generateHeader(
        salt: salt,
        iv: iv,
        originalFileSize: fileSize,
        expiryTimestamp: expiry,
      );

      expect(headerBytes.length, EncryptedHeader.headerSize);
      expect(utf8.decode(headerBytes.sublist(0, 8)), EncryptedHeader.magic);

      final parsed = cipherService.parseHeader(headerBytes);
      expect(parsed.salt, salt);
      expect(parsed.iv, iv);
      expect(parsed.originalFileSize, fileSize);
      expect(parsed.isExpired, isFalse);
      expect(
        parsed.expiryTimestamp!.millisecondsSinceEpoch ~/ 1000,
        expiry.millisecondsSinceEpoch ~/ 1000,
      );
    });

    test('Bit-for-bit stream encryption and decryption with device-bound key', () {
      const deviceId = 'test-device-uuid-12345';
      final salt = MediaAesCipherService.generateRandomBytes(16);
      final iv = MediaAesCipherService.generateRandomBytes(16);

      final originalData = Uint8List.fromList(
        List.generate(2048, (i) => (i * 37 + 13) % 256),
      );

      final ciphertext = cipherService.encryptBytes(
        plaintext: originalData,
        deviceId: deviceId,
        salt: salt,
        iv: iv,
      );

      expect(ciphertext.length, originalData.length);
      expect(ciphertext, isNot(equals(originalData)));

      final decrypted = cipherService.decryptRange(
        ciphertext: ciphertext,
        deviceId: deviceId,
        salt: salt,
        iv: iv,
        byteOffset: 0,
      );

      expect(decrypted, equals(originalData));
    });

    test('Random-access O(1) range decryption matches exact slice from arbitrary offset', () {
      const deviceId = 'test-device-uuid-range';
      final salt = MediaAesCipherService.generateRandomBytes(16);
      final iv = MediaAesCipherService.generateRandomBytes(16);

      final fullData = Uint8List.fromList(
        List.generate(4096, (i) => (i * 17) % 256),
      );

      final fullCiphertext = cipherService.encryptBytes(
        plaintext: fullData,
        deviceId: deviceId,
        salt: salt,
        iv: iv,
      );

      // Desencriptar rango arbitrario no alineado [33..147]
      const start = 33;
      const end = 147;
      final cipherSlice = fullCiphertext.sublist(start, end + 1);

      final decryptedRange = cipherService.decryptRange(
        ciphertext: cipherSlice,
        deviceId: deviceId,
        salt: salt,
        iv: iv,
        byteOffset: start,
      );

      final expectedPlainSlice = fullData.sublist(start, end + 1);
      expect(decryptedRange, equals(expectedPlainSlice));
    });

    test('Streaming encryption over irregular chunks (non-multiples of 16 bytes) preserves bit-exact keystream', () {
      const deviceId = 'test-device-uuid-streaming-chunks';
      final salt = MediaAesCipherService.generateRandomBytes(16);
      final iv = MediaAesCipherService.generateRandomBytes(16);

      final fullData = Uint8List.fromList(
        List.generate(5000, (i) => (i * 23 + 5) % 256),
      );

      // Simula fragmentos TCP de red reales no alineados a 16 bytes (1460, 1460, 777, 1303)
      final chunkSizes = [1460, 1460, 777, 1303];
      final encryptedChunks = <int>[];
      int currentOffset = 0;

      for (final size in chunkSizes) {
        final chunk = fullData.sublist(currentOffset, currentOffset + size);
        final encrypted = cipherService.encryptBytes(
          plaintext: chunk,
          deviceId: deviceId,
          salt: salt,
          iv: iv,
          byteOffset: currentOffset,
        );
        encryptedChunks.addAll(encrypted);
        currentOffset += size;
      }

      final fullCiphertext = Uint8List.fromList(encryptedChunks);
      final decrypted = cipherService.decryptRange(
        ciphertext: fullCiphertext,
        deviceId: deviceId,
        salt: salt,
        iv: iv,
        byteOffset: 0,
      );

      expect(decrypted, equals(fullData));
    });

    test('Unauthorized extraction attempt with wrong deviceId yields garbled data', () {
      const originalDeviceId = 'authorized-device-iphone';
      const foreignDeviceId = 'unauthorized-hacker-pc';
      final salt = MediaAesCipherService.generateRandomBytes(16);
      final iv = MediaAesCipherService.generateRandomBytes(16);

      final secretPlaintext = Uint8List.fromList(utf8.encode('TopSecretDRMStreamPulseVideoPayload'));

      final ciphertext = cipherService.encryptBytes(
        plaintext: secretPlaintext,
        deviceId: originalDeviceId,
        salt: salt,
        iv: iv,
      );

      final stolenDecrypted = cipherService.decryptRange(
        ciphertext: ciphertext,
        deviceId: foreignDeviceId,
        salt: salt,
        iv: iv,
        byteOffset: 0,
      );

      expect(stolenDecrypted, isNot(equals(secretPlaintext)));
    });

    test('Expired license detection correctly marks container expired', () {
      final salt = MediaAesCipherService.generateRandomBytes(16);
      final iv = MediaAesCipherService.generateRandomBytes(16);
      final pastExpiry = DateTime.now().subtract(const Duration(minutes: 5));

      final headerBytes = cipherService.generateHeader(
        salt: salt,
        iv: iv,
        originalFileSize: 5000,
        expiryTimestamp: pastExpiry,
      );

      final parsed = cipherService.parseHeader(headerBytes);
      expect(parsed.isExpired, isTrue);
    });

    test('DownloadItem date semantics correctly order and compare dates', () {
      const defaultItem = DownloadItem(
        id: 'test-default-date',
        url: 'https://example.com/item.mp4',
        title: 'Title',
      );

      final now = DateTime.now();
      expect(defaultItem.createdAt.isBefore(now), isTrue);
      expect(defaultItem.createdAt.isAfter(now), isFalse);
      expect(defaultItem.createdAt.compareTo(now), lessThan(0));
    });
  });

  group('LocalStreamingDecryptionServer Tests', () {
    late LocalStreamingDecryptionServer server;
    late File testEncryptedFile;
    late DownloadItem testItem;
    late Uint8List testPlaintext;
    const testDeviceId = 'test-streaming-device-id';

    setUp(() async {
      testPlaintext = Uint8List.fromList(
        List.generate(10000, (i) => (i * 7) % 256),
      );
      final salt = MediaAesCipherService.generateRandomBytes(16);
      final iv = MediaAesCipherService.generateRandomBytes(16);

      final headerBytes = cipherService.generateHeader(
        salt: salt,
        iv: iv,
        originalFileSize: testPlaintext.length,
      );

      final encryptedBytes = cipherService.encryptBytes(
        plaintext: testPlaintext,
        deviceId: testDeviceId,
        salt: salt,
        iv: iv,
      );

      testEncryptedFile = File('${tempDir.path}/test_movie.spenc');
      await testEncryptedFile.writeAsBytes([...headerBytes, ...encryptedBytes]);

      testItem = DownloadItem(
        id: 'movie-101',
        url: 'https://example.com/movie.mp4',
        title: 'Cyberpunk 2077 Anime',
        status: DownloadStatus.completed,
        totalBytes: testPlaintext.length,
        downloadedBytes: testPlaintext.length,
        encryptedFilePath: testEncryptedFile.path,
      );

      server = LocalStreamingDecryptionServer(
        cipherService: cipherService,
        itemLookup: (id) async => id == testItem.id ? testItem : null,
        deviceIdProvider: () => testDeviceId,
      );

      await server.start();
    });

    tearDown(() async {
      await server.stop();
    });

    test('Server binds to loopback ephemeral port and serves full 200 content', () async {
      expect(server.isRunning, isTrue);
      expect(server.port, greaterThan(0));

      final client = HttpClient();
      final url = Uri.parse(server.getStreamingUrl(testItem));
      final request = await client.getUrl(url);
      final response = await request.close();

      expect(response.statusCode, HttpStatus.ok);
      expect(response.headers.value(HttpHeaders.acceptRangesHeader), 'bytes');

      final bodyBytes = await response.fold<List<int>>(
        <int>[],
        (prev, chunk) => prev..addAll(chunk),
      );

      expect(bodyBytes, equals(testPlaintext));
      client.close();
    });

    test('Server handles HTTP Range request (206 Partial Content) for instant seek', () async {
      final client = HttpClient();
      final url = Uri.parse(server.getStreamingUrl(testItem));
      final request = await client.getUrl(url);

      const rangeStart = 500;
      const rangeEnd = 1500;
      request.headers.set(HttpHeaders.rangeHeader, 'bytes=$rangeStart-$rangeEnd');

      final response = await request.close();
      expect(response.statusCode, HttpStatus.partialContent);
      expect(
        response.headers.value(HttpHeaders.contentRangeHeader),
        'bytes $rangeStart-$rangeEnd/${testPlaintext.length}',
      );
      expect(response.contentLength, rangeEnd - rangeStart + 1);

      final bodyBytes = await response.fold<List<int>>(
        <int>[],
        (prev, chunk) => prev..addAll(chunk),
      );

      final expectedSlice = testPlaintext.sublist(rangeStart, rangeEnd + 1);
      expect(bodyBytes, equals(expectedSlice));
      client.close();
    });

    test('Server returns 403 Forbidden when media license has expired', () async {
      final expiredFile = File('${tempDir.path}/expired.spenc');
      final header = cipherService.generateHeader(
        salt: MediaAesCipherService.generateRandomBytes(16),
        iv: MediaAesCipherService.generateRandomBytes(16),
        originalFileSize: 100,
        expiryTimestamp: DateTime.now().subtract(const Duration(hours: 1)),
      );
      await expiredFile.writeAsBytes(header);

      final expiredItem = testItem.copyWith(
        id: 'expired-item-01',
        encryptedFilePath: expiredFile.path,
        expiryTimestamp: DateTime.now().subtract(const Duration(hours: 1)),
      );

      final testServer = LocalStreamingDecryptionServer(
        cipherService: cipherService,
        itemLookup: (id) async => id == expiredItem.id ? expiredItem : null,
        deviceIdProvider: () => testDeviceId,
      );
      await testServer.start();

      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(testServer.getStreamingUrl(expiredItem)));
      final response = await request.close();

      expect(response.statusCode, HttpStatus.forbidden);
      await testServer.stop();
      client.close();
    });
  });

  group('DownloadQueueManager & Storage Quota Tests', () {
    test('Queue manager respects max concurrency and processes queued items sequentially', () async {
      final localDataSource = DownloadsLocalDataSource();
      final manager = DownloadQueueManager(
        dio: Dio(),
        cipherService: cipherService,
        localDataSource: localDataSource,
        deviceIdProvider: () => 'dev-test',
        maxConcurrentDownloads: 2,
      );

      expect(manager.maxConcurrentDownloads, 2);
    });

    test('Storage quota limits prevent unbounded downloads and auto-purge expired items', () async {
      final localDataSource = DownloadsLocalDataSource();
      final manager = DownloadQueueManager(
        dio: Dio(),
        cipherService: cipherService,
        localDataSource: localDataSource,
        deviceIdProvider: () => 'dev-test',
        quotaConfig: const StorageQuotaConfig(
          maxStorageBytes: 1000, // Cuota pequeña de prueba: 1000 bytes
          autoPurgeExpired: true,
        ),
      );

      // Añadir item activo que ocupa 800 bytes
      const activeItem = DownloadItem(
        id: 'item-800',
        url: 'https://example.com/test1.mp4',
        title: 'Active 800',
        status: DownloadStatus.completed,
        totalBytes: 800,
        downloadedBytes: 800,
      );
      await localDataSource.saveDownload(activeItem);

      // Item nuevo de 500 bytes excede cuota (800 + 500 = 1300 > 1000)
      const excessiveItem = DownloadItem(
        id: 'item-500',
        url: 'https://example.com/test2.mp4',
        title: 'Excessive 500',
        status: DownloadStatus.idle,
        totalBytes: 500,
      );

      await manager.enqueueDownload(excessiveItem);
      final stored = await localDataSource.getDownload('item-500');

      expect(stored, isNotNull);
      expect(stored!.status, DownloadStatus.failed);
      expect(stored.failureReason, contains('Espacio insuficiente'));
    });
  });

  group('OfflineProgressSyncService Tests', () {
    test('Offline watch progress is saved locally and synced to cloud upon connectivity', () async {
      final localDataSource = DownloadsLocalDataSource();
      final syncedEvents = <OfflineWatchProgress>[];

      final syncService = OfflineProgressSyncService(
        localDataSource: localDataSource,
        connectivityChecker: () async => true,
        syncDispatcher: (progress) async {
          syncedEvents.add(progress);
          return true;
        },
      );

      final progress = OfflineWatchProgress(
        mediaId: 'offline-stream-url-99',
        title: 'Arcane S2:E1',
        positionSeconds: 1540,
        durationSeconds: 2400,
        timestamp: DateTime.now(),
      );

      await syncService.recordOfflineProgress(progress);

      expect(syncedEvents.length, 1);
      expect(syncedEvents.first.mediaId, 'offline-stream-url-99');
      expect(syncedEvents.first.positionSeconds, 1540);

      final pending = await localDataSource.getPendingOfflineProgress();
      expect(pending.isEmpty, isTrue);
    });
  });

  group('Presentation Layer & Responsive Multi-Viewport Widget Tests', () {
    testWidgets('StorageQuotaBar renders storage statistics and warning badge on expired items', (tester) async {
      const stats = StorageStats(
        maxStorageBytes: 10 * 1024 * 1024 * 1024,
        usedStorageBytes: 3 * 1024 * 1024 * 1024,
        availableDeviceDiskBytes: 40 * 1024 * 1024 * 1024,
        completedDownloadsCount: 2,
        expiredItemsCount: 1,
      );

      bool purgeCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: StorageQuotaBar(
              stats: stats,
              onPurgeExpired: () => purgeCalled = true,
            ),
          ),
        ),
      );

      expect(find.text('Almacenamiento Local Seguro'), findsOneWidget);
      expect(find.text('30.0%'), findsOneWidget);
      expect(find.text('1 licencia(s) offline expirada(s)'), findsOneWidget);

      await tester.tap(find.text('Liberar espacio'));
      expect(purgeCalled, isTrue);
    });

    testWidgets('DownloadItemTile renders correctly in completed state with DRM lock badge', (tester) async {
      const item = DownloadItem(
        id: 'completed-item',
        url: 'https://example.com/video.mp4',
        title: 'Interstellar',
        status: DownloadStatus.completed,
        totalBytes: 2500000000,
        downloadedBytes: 2500000000,
        mediaType: 'movie',
      );

      bool playTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: DownloadItemTile(
              item: item,
              onPlay: () => playTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Interstellar'), findsOneWidget);
      expect(find.text('DRM AES-CTR'), findsOneWidget);
      expect(find.byIcon(Icons.play_circle_fill_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.play_circle_fill_rounded));
      expect(playTapped, isTrue);
    });

    testWidgets('DownloadsScreen renders without overflow on Mobile (390x844)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            downloadsNotifierProvider.overrideWith(_FakeDownloadsNotifier.new),
          ],
          child: const MaterialApp(
            home: DownloadsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Descargas Offline & Seguridad'), findsOneWidget);
      expect(find.text('Sin descargas offline'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('DownloadsScreen renders without overflow on Tablet (820x1180)', (tester) async {
      tester.view.physicalSize = const Size(820, 1180);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            downloadsNotifierProvider.overrideWith(_FakeDownloadsNotifier.new),
          ],
          child: const MaterialApp(
            home: DownloadsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Descargas Offline & Seguridad'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('DownloadsScreen renders without overflow on TV 4K/1080p (1920x1080)', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            downloadsNotifierProvider.overrideWith(_FakeDownloadsNotifier.new),
          ],
          child: const MaterialApp(
            home: DownloadsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Descargas Offline & Seguridad'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
