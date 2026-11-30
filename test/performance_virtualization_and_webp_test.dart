import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iptv_stream_app/core/image/data/optimizers/image_url_optimizer_impl.dart';
import 'package:iptv_stream_app/core/image/domain/entities/image_dimension_tier.dart';
import 'package:iptv_stream_app/core/performance/app_disk_image_cache_manager.dart';
import 'package:iptv_stream_app/core/performance/app_image_cache_manager.dart';
import 'package:iptv_stream_app/core/performance/scroll_performance_config.dart';
import 'package:iptv_stream_app/core/widgets/optimized_network_image.dart';
import 'package:iptv_stream_app/core/widgets/virtualized_horizontal_list.dart';
import 'package:iptv_stream_app/core/widgets/virtualized_media_grid.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Prompt 78: AppImageCacheManager Unit Tests', () {
    test('AppImageCacheManager.init configures PaintingBinding cache limits', () {
      AppImageCacheManager.init();

      final binding = PaintingBinding.instance;
      expect(binding.imageCache.maximumSizeBytes, equals(AppImageCacheManager.defaultMaxSizeBytes));
      expect(binding.imageCache.maximumSize, equals(AppImageCacheManager.defaultMaxSize));
    });

    test('AppImageCacheManager.getMetrics exposes valid telemetry and formatting', () {
      AppImageCacheManager.init();
      final metrics = AppImageCacheManager.getMetrics();

      expect(metrics.maximumSizeBytes, equals(50 * 1024 * 1024));
      expect(metrics.maximumSize, equals(150));
      expect(metrics.currentSizeBytes, isNonNegative);
      expect(metrics.currentSize, isNonNegative);

      expect(AppImageCacheManager.formatBytes(1024), equals('1.0 KB'));
      expect(AppImageCacheManager.formatBytes(50 * 1024 * 1024), equals('50.0 MB'));
      expect(AppImageCacheManager.formatBytes(500), equals('500 B'));
    });

    test('AppImageCacheManager.onLowMemory clears live and pending cache', () {
      AppImageCacheManager.init();
      AppImageCacheManager.onLowMemory();

      final binding = PaintingBinding.instance;
      expect(binding.imageCache.currentSize, equals(0));
      expect(binding.imageCache.currentSizeBytes, equals(0));
    });

    test('AppImageCacheManager.setCacheLimits applies custom configurations safely', () {
      AppImageCacheManager.setCacheLimits(
        maxSizeBytes: 20 * 1024 * 1024,
        maxEntries: 80,
      );

      final binding = PaintingBinding.instance;
      expect(binding.imageCache.maximumSizeBytes, equals(20 * 1024 * 1024));
      expect(binding.imageCache.maximumSize, equals(80));

      // Reset to default
      AppImageCacheManager.init();
      expect(binding.imageCache.maximumSizeBytes, equals(AppImageCacheManager.defaultMaxSizeBytes));
    });
  });

  group('Prompt 78: ImageUrlOptimizer Unit Tests', () {
    const optimizer = ImageUrlOptimizerImpl();

    test('optimizes TMDB image URLs to exact tier dimensions', () {
      const originalTmdb = 'https://image.tmdb.org/t/p/original/wwemzKWzjKYJFfCeiB57q3r4Bcm.png';
      const w500Tmdb = 'https://image.tmdb.org/t/p/w500/wwemzKWzjKYJFfCeiB57q3r4Bcm.jpg';

      // Thumbnail -> w185
      final thumbUrl = optimizer.optimizeUrl(originalTmdb, tier: ImageDimensionTier.thumbnail);
      expect(thumbUrl, equals('https://image.tmdb.org/t/p/w185/wwemzKWzjKYJFfCeiB57q3r4Bcm.png'));

      // PosterCard -> w342
      final cardUrl = optimizer.optimizeUrl(originalTmdb, tier: ImageDimensionTier.posterCard);
      expect(cardUrl, equals('https://image.tmdb.org/t/p/w342/wwemzKWzjKYJFfCeiB57q3r4Bcm.png'));

      // BackdropBanner -> w780
      final backdropUrl = optimizer.optimizeUrl(w500Tmdb, tier: ImageDimensionTier.backdropBanner);
      expect(backdropUrl, equals('https://image.tmdb.org/t/p/w780/wwemzKWzjKYJFfCeiB57q3r4Bcm.jpg'));

      // Billboard -> w780
      final billboardUrl = optimizer.optimizeUrl(originalTmdb, tier: ImageDimensionTier.billboard);
      expect(billboardUrl, equals('https://image.tmdb.org/t/p/w780/wwemzKWzjKYJFfCeiB57q3r4Bcm.png'));
    });

    test('optimizes Wikimedia Commons image URLs correctly for SVG and PNG', () {
      const wikiSvg = 'https://upload.wikimedia.org/wikipedia/commons/a/a4/Flag_of_the_United_States.svg';
      final thumbSvg = optimizer.optimizeUrl(wikiSvg, tier: ImageDimensionTier.thumbnail);
      expect(thumbSvg, contains('/thumb/'));
      expect(thumbSvg, contains('/160px-Flag_of_the_United_States.svg.png'));

      const wikiPng = 'https://upload.wikimedia.org/wikipedia/commons/2/20/Logo_Canal_Sur.png';
      final thumbPng = optimizer.optimizeUrl(wikiPng, tier: ImageDimensionTier.thumbnail);
      expect(thumbPng, contains('/thumb/'));
      expect(thumbPng, contains('/160px-Logo_Canal_Sur.png'));
      expect(thumbPng.endsWith('.png.png'), isFalse);
    });

    test('preserves generic image URLs untouched', () {
      const genericUrl = 'https://example.com/stream/custom_logo.png';
      final result = optimizer.optimizeUrl(genericUrl, tier: ImageDimensionTier.posterCard);
      expect(result, equals(genericUrl));
    });
  });

  group('Prompt 78: ImageDimensionTier Specifications', () {
    test('ImageDimensionTier has correct target and memCache constraints', () {
      expect(ImageDimensionTier.thumbnail.targetWidth, equals(88));
      expect(ImageDimensionTier.thumbnail.targetHeight, equals(88));
      expect(ImageDimensionTier.thumbnail.memCacheWidth, equals(176));
      expect(ImageDimensionTier.thumbnail.memCacheHeight, equals(176));

      expect(ImageDimensionTier.posterCard.targetWidth, equals(135));
      expect(ImageDimensionTier.posterCard.targetHeight, equals(200));
      expect(ImageDimensionTier.posterCard.memCacheWidth, equals(270));
      expect(ImageDimensionTier.posterCard.memCacheHeight, equals(400));

      expect(ImageDimensionTier.posterDetail.targetWidth, equals(300));
      expect(ImageDimensionTier.posterDetail.targetHeight, equals(450));
      expect(ImageDimensionTier.posterDetail.memCacheWidth, equals(600));
      expect(ImageDimensionTier.posterDetail.memCacheHeight, equals(900));

      expect(ImageDimensionTier.backdropBanner.targetWidth, equals(400));
      expect(ImageDimensionTier.backdropBanner.targetHeight, equals(225));
      expect(ImageDimensionTier.backdropBanner.memCacheWidth, equals(800));
      expect(ImageDimensionTier.backdropBanner.memCacheHeight, equals(450));

      expect(ImageDimensionTier.billboard.targetWidth, equals(500));
      expect(ImageDimensionTier.billboard.targetHeight, equals(280));
      expect(ImageDimensionTier.billboard.memCacheWidth, equals(1000));
      expect(ImageDimensionTier.billboard.memCacheHeight, equals(560));
    });
  });

  group('Prompt 78: OptimizedNetworkImage Widget Tests', () {
    testWidgets('renders RepaintBoundary and error placeholder for blank URL', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OptimizedNetworkImage(
              imageUrl: '',
              tier: ImageDimensionTier.thumbnail,
              errorWidget: Icon(Icons.broken_image, key: Key('error_icon')),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(RepaintBoundary), findsWidgets);
      expect(find.byKey(const Key('error_icon')), findsOneWidget);
    });

    testWidgets('provides default placeholder when none supplied for empty URL', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OptimizedNetworkImage(
              imageUrl: '',
              tier: ImageDimensionTier.posterCard,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(RepaintBoundary), findsWidgets);
      expect(find.byIcon(Icons.movie_outlined), findsOneWidget);
    });

    testWidgets('enforces non-null memCacheWidth and memCacheHeight clamped between bounds', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OptimizedNetworkImage(
              imageUrl: 'https://example.com/test.jpg',
              tier: ImageDimensionTier.thumbnail,
            ),
          ),
        ),
      );

      final cachedImage = tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
      expect(cachedImage.memCacheWidth, isNotNull);
      expect(cachedImage.memCacheHeight, isNotNull);
      expect(cachedImage.memCacheWidth!, inInclusiveRange(60, 1080));
      expect(cachedImage.memCacheHeight!, inInclusiveRange(60, 1920));
      expect(cachedImage.cacheManager, equals(AppDiskImageCacheManager.instance.cacheManager));
    });
  });

  group('Prompt 78: VirtualizedHorizontalList Widget Tests', () {
    testWidgets('renders fixed itemExtent and scrolls smoothly', (tester) async {
      final items = List.generate(20, (i) => 'Item $i');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 200,
              child: VirtualizedHorizontalList(
                itemCount: items.length,
                itemExtent: ScrollPerformanceConfig.itemExtentVodCard,
                itemBuilder: (context, index) {
                  return Container(
                    width: ScrollPerformanceConfig.itemExtentVodCard,
                    color: Colors.primaries[index % Colors.primaries.length],
                    child: Center(child: Text(items[index])),
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Item 0'), findsOneWidget);
      expect(find.text('Item 1'), findsOneWidget);

      // Perform fling scroll to test virtualization
      await tester.fling(find.byType(ListView), const Offset(-500, 0), 1000);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('Prompt 78: VirtualizedMediaGrid Widget Tests', () {
    testWidgets('renders GridView with virtualization and 0 errors', (tester) async {
      final items = List.generate(30, (i) => 'Grid $i');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VirtualizedMediaGrid(
              itemCount: items.length,
              crossAxisCount: 3,
              itemBuilder: (context, index) {
                return Container(
                  color: Colors.blueGrey,
                  child: Center(child: Text(items[index])),
                );
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Grid 0'), findsOneWidget);
      expect(find.text('Grid 1'), findsOneWidget);

      // Scroll vertically
      await tester.drag(find.byType(GridView), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders as Sliver inside CustomScrollView', (tester) async {
      final items = List.generate(15, (i) => 'Sliver $i');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(
                  child: SizedBox(height: 50, child: Text('Header')),
                ),
                VirtualizedMediaGrid(
                  isSliver: true,
                  itemCount: items.length,
                  crossAxisCount: 3,
                  itemBuilder: (context, index) {
                    return Container(
                      color: Colors.teal,
                      child: Center(child: Text(items[index])),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Header'), findsOneWidget);
      expect(find.text('Sliver 0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Prompt 78: Multi-Viewport Responsive Tests (Zero RenderFlex Overflows)', () {
    const viewports = <String, Size>{
      'Narrow Mobile (320 x 568)': Size(320, 568),
      'Standard Mobile (375 x 812)': Size(375, 812),
      'Tablet (834 x 1194)': Size(834, 1194),
      'Smart TV (1920 x 1080)': Size(1920, 1080),
    };

    for (final entry in viewports.entries) {
      testWidgets('renders virtualized carousel and grid on ${entry.key} without overflow', (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 180,
                      child: VirtualizedHorizontalList(
                        itemCount: 10,
                        itemExtent: 145.0,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.only(right: 8),
                            color: Colors.purple,
                            child: Center(child: Text('Card $index')),
                          );
                        },
                      ),
                    ),
                  ),
                  VirtualizedMediaGrid(
                    isSliver: true,
                    itemCount: 12,
                    crossAxisCount: entry.value.width >= 800 ? 5 : 3,
                    itemBuilder: (context, index) {
                      return Container(
                        color: Colors.indigo,
                        child: Center(child: Text('Grid Item $index')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('OptimizedNetworkImage handles double.infinity width and height safely without throwing UnsupportedError', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 200,
              child: OptimizedNetworkImage(
                imageUrl: 'https://image.tmdb.org/t/p/w500/test.jpg',
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
