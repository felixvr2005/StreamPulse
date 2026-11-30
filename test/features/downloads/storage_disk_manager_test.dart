import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

import 'package:iptv_stream_app/features/downloads/data/services/storage_disk_manager.dart';

void main() {
  group('StorageDiskManager TDD Tests', () {
    late Directory tempDir;
    late StorageDiskManager diskManager;
    int simulatedFreeDiskSpace = 1000 * 1024 * 1024; // 1000 MB

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('storage_disk_manager_test_');
      simulatedFreeDiskSpace = 1000 * 1024 * 1024; // 1000 MB
      diskManager = StorageDiskManager(
        downloadsDirectoryProvider: () async => tempDir,
        freeDiskSpaceChecker: (dir) async => simulatedFreeDiskSpace,
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('verifies constant kMinDiskHeadroom is exactly 200MB (209,715,200 bytes)', () {
      expect(StorageDiskManager.kMinDiskHeadroom, equals(200 * 1024 * 1024));
    });

    test('hasSufficientSpace returns true when free space exceeds required bytes plus 200MB headroom', () async {
      // 500 MB free, 200 MB download -> remaining 300 MB > 200 MB headroom => ALLOW
      simulatedFreeDiskSpace = 500 * 1024 * 1024;
      final requiredBytes = 200 * 1024 * 1024;

      final canDownload = await diskManager.hasSufficientSpace(requiredBytes: requiredBytes);
      expect(canDownload, isTrue);
    });

    test('hasSufficientSpace returns false when free space minus required bytes is less than 200MB headroom', () async {
      // 300 MB free, 150 MB download -> remaining 150 MB < 200 MB headroom => DENY
      simulatedFreeDiskSpace = 300 * 1024 * 1024;
      final requiredBytes = 150 * 1024 * 1024;

      final canDownload = await diskManager.hasSufficientSpace(requiredBytes: requiredBytes);
      expect(canDownload, isFalse);
    });

    test('hasSufficientSpace returns false when required bytes exceed free disk space', () async {
      simulatedFreeDiskSpace = 100 * 1024 * 1024;
      final requiredBytes = 500 * 1024 * 1024;

      final canDownload = await diskManager.hasSufficientSpace(requiredBytes: requiredBytes);
      expect(canDownload, isFalse);
    });

    test('creates .part file and retrieves part file handle correctly', () async {
      const downloadId = 'movie_dl_001';
      final partFile = await diskManager.createPartFile(downloadId);

      expect(await partFile.exists(), isTrue);
      expect(partFile.path.endsWith('$downloadId.part'), isTrue);

      final fetchedFile = await diskManager.getPartFile(downloadId);
      expect(fetchedFile.path, equals(partFile.path));
    });

    test('purgePartFile removes .part and temporary files cleanly', () async {
      const downloadId = 'movie_dl_002';
      final partFile = await diskManager.createPartFile(downloadId);
      final tmpFile = File('${tempDir.path}/$downloadId.tmp');
      await tmpFile.writeAsString('partial temp data');

      expect(await partFile.exists(), isTrue);
      expect(await tmpFile.exists(), isTrue);

      // Purge
      await diskManager.purgePartFile(downloadId);

      expect(await partFile.exists(), isFalse);
      expect(await tmpFile.exists(), isFalse);
    });

    test('handleDownloadFailedOrCancelled removes .part and temp files immediately', () async {
      const downloadId = 'movie_dl_cancelled';
      final partFile = await diskManager.createPartFile(downloadId);
      await partFile.writeAsBytes([1, 2, 3, 4, 5]);

      expect(await partFile.exists(), isTrue);

      await diskManager.handleDownloadFailedOrCancelled(downloadId);

      expect(await partFile.exists(), isFalse);
    });

    test('cleanupOrphanedFiles purges dangling .part and .tmp files on startup while preserving known downloads', () async {
      // 1. Create known active and completed files
      final activePart = File('${tempDir.path}/active_dl.part')..writeAsStringSync('active');
      final completedFile = File('${tempDir.path}/completed_dl.spenc')..writeAsStringSync('completed');

      // 2. Create orphaned/abandoned files from aborted sessions
      final orphanPart1 = File('${tempDir.path}/orphan_1.part')..writeAsStringSync('abandoned 1');
      final orphanPart2 = File('${tempDir.path}/orphan_2.part')..writeAsStringSync('abandoned 2');
      final orphanTmp = File('${tempDir.path}/orphan_3.tmp')..writeAsStringSync('temp residue');

      // Act: run startup orphan cleanup
      final purgedCount = await diskManager.cleanupOrphanedFiles(
        knownDownloadIds: ['active_dl', 'completed_dl'],
      );

      // Assert
      expect(purgedCount, equals(3));
      expect(await orphanPart1.exists(), isFalse);
      expect(await orphanPart2.exists(), isFalse);
      expect(await orphanTmp.exists(), isFalse);

      // Active and completed must be kept untouched
      expect(await activePart.exists(), isTrue);
      expect(await completedFile.exists(), isTrue);
    });
  });
}
