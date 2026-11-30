import 'dart:io';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/performance/app_disk_image_cache_manager.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  final Directory dir;
  FakePathProviderPlatform(this.dir);

  @override
  Future<String?> getTemporaryPath() async => dir.path;

  @override
  Future<String?> getApplicationSupportPath() async => dir.path;

  @override
  Future<String?> getApplicationDocumentsPath() async => dir.path;
}

class MockCacheManager extends Mock implements CacheManager {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 2: AppDiskImageCacheManager Unit Tests', () {
    late Directory rootTempDir;
    late Directory tempTestDir;
    late AppDiskImageCacheManager cacheManager;
    late MockCacheManager mockCacheManager;
    late PathProviderPlatform originalPlatform;

    setUpAll(() async {
      rootTempDir = await Directory.systemTemp.createTemp('disk_cache_root_');
      originalPlatform = PathProviderPlatform.instance;
      PathProviderPlatform.instance = FakePathProviderPlatform(rootTempDir);
    });

    tearDownAll(() async {
      PathProviderPlatform.instance = originalPlatform;
      try {
        if (await rootTempDir.exists()) {
          await rootTempDir.delete(recursive: true);
        }
      } catch (_) {}
    });

    setUp(() async {
      tempTestDir = await Directory('${rootTempDir.path}/${DateTime.now().microsecondsSinceEpoch}').create(recursive: true);
      mockCacheManager = MockCacheManager();
      when(() => mockCacheManager.emptyCache()).thenAnswer((_) async {});
      cacheManager = AppDiskImageCacheManager.custom(
        customCacheManager: mockCacheManager,
        cacheDirProvider: () async => tempTestDir,
        maxDiskSizeBytes: 1024 * 1024, // 1 MB for testing
      );
    });

    test('default configuration has correct parameters', () {
      final defaultManager = AppDiskImageCacheManager.instance;
      expect(AppDiskImageCacheManager.cacheKey, equals('stream_pulse_disk_image_cache'));
      expect(AppDiskImageCacheManager.defaultMaxDiskSizeBytes, equals(300 * 1024 * 1024));
      expect(AppDiskImageCacheManager.defaultMaxNrOfCacheObjects, equals(500));
      expect(AppDiskImageCacheManager.defaultStalePeriod, equals(const Duration(days: 14)));
      expect(defaultManager.cacheManager, isA<CacheManager>());
    });

    test('getDiskUsageBytes returns 0 for empty directory', () async {
      final usage = await cacheManager.getDiskUsageBytes();
      expect(usage, equals(0));
    });

    test('getDiskUsageBytes aggregates file sizes correctly', () async {
      final file1 = File('${tempTestDir.path}/img1.jpg');
      final file2 = File('${tempTestDir.path}/img2.jpg');
      await file1.writeAsBytes(List.filled(2048, 1));
      await file2.writeAsBytes(List.filled(4096, 2));

      final usage = await cacheManager.getDiskUsageBytes();
      expect(usage, equals(6144));
    });

    test('enforceDiskBudget does not delete files when within budget', () async {
      final file = File('${tempTestDir.path}/img.jpg');
      await file.writeAsBytes(List.filled(500, 1));

      final freed = await cacheManager.enforceDiskBudget(maxBytes: 1000);
      expect(freed, equals(0));
      expect(await file.exists(), isTrue);
    });

    test('enforceDiskBudget purges oldest files first in LRU order when exceeding budget', () async {
      final now = DateTime.now();
      final oldFile = File('${tempTestDir.path}/old.jpg');
      final newFile = File('${tempTestDir.path}/new.jpg');

      await oldFile.writeAsBytes(List.filled(1000, 1));
      await oldFile.setLastModified(now.subtract(const Duration(days: 2)));

      await newFile.writeAsBytes(List.filled(1000, 2));
      await newFile.setLastModified(now);

      // Total usage is 2000 bytes. Budget is 1500 bytes.
      // Oldest file (1000 bytes) should be deleted, new file should remain.
      final freed = await cacheManager.enforceDiskBudget(maxBytes: 1500);

      expect(freed, equals(1000));
      expect(await oldFile.exists(), isFalse);
      expect(await newFile.exists(), isTrue);

      final remainingUsage = await cacheManager.getDiskUsageBytes();
      expect(remainingUsage, equals(1000));
    });

    test('clearDiskCache removes all files in cache directory and invokes emptyCache', () async {
      final file1 = File('${tempTestDir.path}/file1.bin');
      final file2 = File('${tempTestDir.path}/file2.bin');
      await file1.writeAsBytes(List.filled(100, 1));
      await file2.writeAsBytes(List.filled(200, 2));

      await cacheManager.clearDiskCache();

      verify(() => mockCacheManager.emptyCache()).called(1);
      expect(await cacheManager.getDiskUsageBytes(), equals(0));
    });
  });
}
