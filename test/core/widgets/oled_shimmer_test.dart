import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/core/widgets/oled_shimmer.dart';
import 'package:iptv_stream_app/core/widgets/oled_skeleton_loaders.dart';
import 'package:iptv_stream_app/core/widgets/skeleton_loader.dart';

void main() {
  group('OledShimmer Widget Tests (TDD)', () {
    testWidgets('renders child widget with OLED base colors and sweep gradient', (tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            backgroundColor: Colors.black,
            body: OledShimmer(
              baseColor: Color(0xFF000000),
              highlightColor: Color(0xFF1E1E1E),
              child: SizedBox(
                width: 100,
                height: 100,
                child: DecoratedBox(decoration: BoxDecoration(color: Colors.black)),
              ),
            ),
          ),
        ),
      );

      // Act & Assert
      expect(find.byType(OledShimmer), findsOneWidget);
      expect(find.byType(SizedBox), findsWidgets);

      // Verify animation progresses without crashing
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('respects enabled: false by not starting continuous animation', (tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OledShimmer(
              enabled: false,
              child: SizedBox(width: 50, height: 50),
            ),
          ),
        ),
      );

      // Act & Assert
      expect(find.byType(OledShimmer), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('OledSkeletonLoaders Geometry Tests (TDD)', () {
    testWidgets('VodCardSkeleton matches exact card geometry 135x220', (tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: VodCardSkeleton(),
            ),
          ),
        ),
      );

      // Act
      final size = tester.getSize(find.byType(VodCardSkeleton));

      // Assert
      expect(size.width, equals(135.0));
      expect(size.height, equals(220.0));
      expect(find.byType(OledShimmer), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('EpgChannelTileSkeleton matches exact 72dp height', (tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 360,
                child: EpgChannelTileSkeleton(),
              ),
            ),
          ),
        ),
      );

      // Act
      final size = tester.getSize(find.byType(EpgChannelTileSkeleton));

      // Assert
      expect(size.height, equals(72.0));
      expect(size.width, equals(360.0));
      expect(find.byType(OledShimmer), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('SportsMatchCardSkeleton matches exact card geometry 290x140', (tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SportsMatchCardSkeleton(),
            ),
          ),
        ),
      );

      // Act
      final size = tester.getSize(find.byType(SportsMatchCardSkeleton));

      // Assert
      expect(size.width, equals(290.0));
      expect(size.height, equals(140.0));
      expect(find.byType(OledShimmer), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('SkeletonBox Updated with Shimmer Support Tests (TDD)', () {
    testWidgets('SkeletonBox renders static Container when shimmer is false', (tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SkeletonBox(
              width: 80,
              height: 20,
              shimmer: false,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(SkeletonBox), findsOneWidget);
      expect(find.byType(OledShimmer), findsNothing);
      final size = tester.getSize(find.byType(SkeletonBox));
      expect(size.width, equals(80.0));
      expect(size.height, equals(20.0));
    });

    testWidgets('SkeletonBox wraps in OledShimmer when shimmer is true', (tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SkeletonBox(
              width: 120,
              height: 40,
              shimmer: true,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(SkeletonBox), findsOneWidget);
      expect(find.byType(OledShimmer), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
