import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/player_screen_lock_pill.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/video_gesture_detector_overlay.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> hapticCalls;

  setUp(() {
    hapticCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        hapticCalls.add(call);
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Widget buildOverlay({
    double initialBrightness = 0.5,
    double initialVolume = 1.0,
    Duration currentPosition = const Duration(seconds: 60),
    Duration totalDuration = const Duration(minutes: 10),
    ValueChanged<double>? onBrightnessChanged,
    ValueChanged<double>? onVolumeChanged,
    ValueChanged<Duration>? onSeek,
    ValueChanged<Duration>? onSeekRelative,
    VoidCallback? onTap,
    bool isLocked = false,
    VoidCallback? onToggleLock,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 800,
            height: 400,
            child: VideoGestureDetectorOverlay(
              initialBrightness: initialBrightness,
              initialVolume: initialVolume,
              currentPosition: currentPosition,
              totalDuration: totalDuration,
              onBrightnessChanged: onBrightnessChanged ?? (_) {},
              onVolumeChanged: onVolumeChanged ?? (_) {},
              onSeek: onSeek ?? (_) {},
              onSeekRelative: onSeekRelative,
              onTap: onTap ?? () {},
              isLocked: isLocked,
              onToggleLock: onToggleLock,
            ),
          ),
        ),
      ),
    );
  }

  group('VideoGestureDetectorOverlay Gesture Tests (TDD)', () {
    testWidgets('vertical drag on left half adjusts brightness 0-100%', (tester) async {
      // Arrange
      double updatedBrightness = 0.5;
      await tester.pumpWidget(
        buildOverlay(
          initialBrightness: 0.5,
          onBrightnessChanged: (val) => updatedBrightness = val,
        ),
      );

      // Act: Drag up on left side (x = 200, y = 200)
      final leftPoint = tester.getCenter(find.byType(VideoGestureDetectorOverlay)).translate(-200, 0);
      await tester.dragFrom(leftPoint, const Offset(0, -120));
      await tester.pump();

      // Assert
      expect(updatedBrightness, greaterThan(0.5));
      expect(find.byIcon(Icons.brightness_high_rounded), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 800));
    });

    testWidgets('vertical drag on right half adjusts volume 0-150% with Boost indicator', (tester) async {
      // Arrange
      double updatedVolume = 1.0;
      await tester.pumpWidget(
        buildOverlay(
          initialVolume: 1.0,
          onVolumeChanged: (val) => updatedVolume = val,
        ),
      );

      // Act: Drag up on right side (x = 600, y = 200)
      final rightPoint = tester.getCenter(find.byType(VideoGestureDetectorOverlay)).translate(200, 0);
      await tester.dragFrom(rightPoint, const Offset(0, -120));
      await tester.pump();

      // Assert: Volume goes into boost territory (> 1.0)
      expect(updatedVolume, greaterThan(1.0));
      expect(find.textContaining('Boost'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 800));
    });

    testWidgets('double tap left jumps -10s with lateral badge ⏪ 10s and HapticFeedback', (tester) async {
      // Arrange
      Duration? relativeSeek;
      await tester.pumpWidget(
        buildOverlay(
          onSeekRelative: (offset) => relativeSeek = offset,
        ),
      );

      // Act: Double tap left half
      final leftPoint = tester.getCenter(find.byType(VideoGestureDetectorOverlay)).translate(-200, 0);
      await tester.tapAt(leftPoint);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(leftPoint);
      await tester.pump();

      // Assert
      expect(relativeSeek, equals(const Duration(seconds: -10)));
      expect(find.text('⏪ 10s'), findsOneWidget);
      expect(hapticCalls.isNotEmpty, isTrue);

      await tester.pump(const Duration(milliseconds: 700));
    });

    testWidgets('double tap right jumps +10s with lateral badge ⏩ 10s and HapticFeedback', (tester) async {
      // Arrange
      Duration? relativeSeek;
      await tester.pumpWidget(
        buildOverlay(
          onSeekRelative: (offset) => relativeSeek = offset,
        ),
      );

      // Act: Double tap right half
      final rightPoint = tester.getCenter(find.byType(VideoGestureDetectorOverlay)).translate(200, 0);
      await tester.tapAt(rightPoint);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(rightPoint);
      await tester.pump();

      // Assert
      expect(relativeSeek, equals(const Duration(seconds: 10)));
      expect(find.text('⏩ 10s'), findsOneWidget);
      expect(hapticCalls.isNotEmpty, isTrue);

      await tester.pump(const Duration(milliseconds: 700));
    });
  });

  group('Tactile Screen Lock & PlayerScreenLockPill Tests (TDD)', () {
    testWidgets('when isLocked is true, all gestures are suppressed and PlayerScreenLockPill is displayed', (tester) async {
      // Arrange
      bool tapped = false;
      double brightness = 0.5;
      double volume = 1.0;
      Duration? seekOffset;

      await tester.pumpWidget(
        buildOverlay(
          isLocked: true,
          onTap: () => tapped = true,
          onBrightnessChanged: (v) => brightness = v,
          onVolumeChanged: (v) => volume = v,
          onSeekRelative: (s) => seekOffset = s,
        ),
      );

      // Assert: Lock pill is visible
      expect(find.byType(PlayerScreenLockPill), findsOneWidget);

      final leftPoint = tester.getCenter(find.byType(VideoGestureDetectorOverlay)).translate(-200, 0);

      // Act: Try tap on overlay
      await tester.tapAt(leftPoint);
      await tester.pump();
      expect(tapped, isFalse);

      // Act: Try vertical drag
      await tester.dragFrom(leftPoint, const Offset(0, -100));
      await tester.pump();
      expect(brightness, equals(0.5));
      expect(volume, equals(1.0));

      // Act: Try double tap
      await tester.tapAt(leftPoint);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(leftPoint);
      await tester.pump();
      expect(seekOffset, isNull);
      expect(find.text('⏪ 10s'), findsNothing);
    });

    testWidgets('PlayerScreenLockPill invokes unlock callback on 1-tap', (tester) async {
      // Arrange
      bool unlocked = false;
      await tester.pumpWidget(
        buildOverlay(
          isLocked: true,
          onToggleLock: () => unlocked = true,
        ),
      );

      // Act
      expect(find.byType(PlayerScreenLockPill), findsOneWidget);
      await tester.tap(find.text('Desbloquear'));
      await tester.pump();

      // Assert
      expect(unlocked, isTrue);
    });
  });
}
