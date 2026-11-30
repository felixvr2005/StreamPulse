import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';
import 'package:iptv_stream_app/features/player/domain/entities/video_aspect_ratio.dart';
import 'package:iptv_stream_app/features/player/presentation/providers/video_player_notifier.dart';
import 'package:iptv_stream_app/features/player/presentation/providers/video_player_state.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/floating_player_bottom_bar.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/player_time_indicator.dart';
import 'package:iptv_stream_app/features/player/presentation/widgets/player_timeline_scrubber.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayer extends Mock implements Player {}

class MockVideoController extends Mock implements VideoController {}

class TestVideoPlayerNotifier extends VideoPlayerNotifier {
  final VideoPlayerState initialState;

  TestVideoPlayerNotifier(super.sources, this.initialState);

  @override
  VideoPlayerState build() {
    return initialState;
  }

  void setPositionAndDuration(Duration position, Duration duration) {
    state = state.copyWith(position: position, duration: duration);
  }

  void setIsPlaying(bool isPlaying) {
    state = state.copyWith(isPlaying: isPlaying);
  }
}

void main() {
  final List<StreamSource> testSources = [
    const StreamSource(url: 'https://stream.test/live.m3u8', label: 'Server 1'),
  ];

  late MockPlayer mockPlayer;
  late MockVideoController mockController;
  late VideoPlayerState baseState;

  setUp(() {
    mockPlayer = MockPlayer();
    mockController = MockVideoController();
    baseState = VideoPlayerState(
      player: mockPlayer,
      controller: mockController,
      sources: testSources,
      position: const Duration(minutes: 5),
      duration: const Duration(minutes: 30),
      isPlaying: true,
    );
  });

  Widget createWidgetUnderTest({
    required Widget child,
    required TestVideoPlayerNotifier notifier,
  }) {
    return ProviderScope(
      overrides: [
        videoPlayerFamilyProvider(testSources).overrideWith(() => notifier),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Center(child: child),
        ),
      ),
    );
  }

  group('Phase 5: PlayerTimelineScrubber Widget Tests', () {
    testWidgets('renders Slider when duration > 0 and calculates correct ms', (tester) async {
      final notifier = TestVideoPlayerNotifier(testSources, baseState);
      Duration? soughtDuration;

      await tester.pumpWidget(
        createWidgetUnderTest(
          notifier: notifier,
          child: PlayerTimelineScrubber(
            sources: testSources,
            onSeek: (val) => soughtDuration = val,
          ),
        ),
      );

      expect(find.byType(Slider), findsOneWidget);
      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.max, equals(const Duration(minutes: 30).inMilliseconds.toDouble()));
      expect(slider.value, equals(const Duration(minutes: 5).inMilliseconds.toDouble()));

      slider.onChanged?.call(const Duration(minutes: 10).inMilliseconds.toDouble());
      expect(soughtDuration, equals(const Duration(minutes: 10)));
    });

    testWidgets('renders SizedBox.shrink when stream is live (duration == Duration.zero)', (tester) async {
      final liveState = baseState.copyWith(duration: Duration.zero);
      final notifier = TestVideoPlayerNotifier(testSources, liveState);

      await tester.pumpWidget(
        createWidgetUnderTest(
          notifier: notifier,
          child: PlayerTimelineScrubber(
            sources: testSources,
            onSeek: (_) {},
          ),
        ),
      );

      expect(find.byType(Slider), findsNothing);
    });
  });

  group('Phase 5: PlayerTimeIndicator Widget Tests', () {
    testWidgets('renders formatted time string when duration > 0', (tester) async {
      final notifier = TestVideoPlayerNotifier(testSources, baseState);

      await tester.pumpWidget(
        createWidgetUnderTest(
          notifier: notifier,
          child: PlayerTimeIndicator(sources: testSources),
        ),
      );

      expect(find.text('05:00 / 30:00'), findsOneWidget);

      // Update position to 5m 12s
      notifier.setPositionAndDuration(const Duration(minutes: 5, seconds: 12), const Duration(minutes: 30));
      await tester.pump();

      expect(find.text('05:12 / 30:00'), findsOneWidget);
    });

    testWidgets('formats hours when media exceeds 1 hour', (tester) async {
      final longState = baseState.copyWith(
        position: const Duration(hours: 1, minutes: 15, seconds: 30),
        duration: const Duration(hours: 2, minutes: 45, seconds: 0),
      );
      final notifier = TestVideoPlayerNotifier(testSources, longState);

      await tester.pumpWidget(
        createWidgetUnderTest(
          notifier: notifier,
          child: PlayerTimeIndicator(sources: testSources),
        ),
      );

      expect(find.text('1:15:30 / 2:45:00'), findsOneWidget);
    });

    testWidgets('renders EN DIRECTO badge when stream is live', (tester) async {
      final liveState = baseState.copyWith(duration: Duration.zero);
      final notifier = TestVideoPlayerNotifier(testSources, liveState);

      await tester.pumpWidget(
        createWidgetUnderTest(
          notifier: notifier,
          child: PlayerTimeIndicator(sources: testSources),
        ),
      );

      expect(find.text('EN DIRECTO'), findsOneWidget);
    });
  });

  group('Phase 5: FloatingPlayerBottomBar Integration & Isolation Tests', () {
    testWidgets('embeds PlayerTimelineScrubber and PlayerTimeIndicator with sources', (tester) async {
      final notifier = TestVideoPlayerNotifier(testSources, baseState);
      bool rewound = false;
      bool forwarded = false;

      await tester.pumpWidget(
        createWidgetUnderTest(
          notifier: notifier,
          child: Stack(
            children: [
              FloatingPlayerBottomBar(
                sources: testSources,
                isPlaying: true,
                aspectRatio: VideoAspectRatio.contain,
                hasAlternativeSources: false,
                onPlayOrPause: () {},
                onSeek: (_) {},
                onRewind10: () => rewound = true,
                onForward10: () => forwarded = true,
                onToggleAspectRatio: () {},
                onToggleOrientation: () {},
              ),
            ],
          ),
        ),
      );

      expect(find.byType(PlayerTimelineScrubber), findsOneWidget);
      expect(find.byType(PlayerTimeIndicator), findsOneWidget);
      expect(find.text('05:00 / 30:00'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.replay_10_rounded));
      expect(rewound, isTrue);

      await tester.tap(find.byIcon(Icons.forward_10_rounded));
      expect(forwarded, isTrue);
    });

    testWidgets('preserves backwards compatibility when position/duration passed without sources', (tester) async {
      Duration? seekTarget;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                FloatingPlayerBottomBar(
                  isPlaying: false,
                  position: const Duration(minutes: 2),
                  duration: const Duration(minutes: 20),
                  aspectRatio: VideoAspectRatio.contain,
                  hasAlternativeSources: false,
                  onPlayOrPause: () {},
                  onSeek: (d) => seekTarget = d,
                  onToggleAspectRatio: () {},
                  onToggleOrientation: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('02:00 / 20:00'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.replay_10_rounded));
      expect(seekTarget, equals(const Duration(minutes: 1, seconds: 50)));
    });
    testWidgets('isolated rebuild: does not rebuild when isPlaying changes', (tester) async {
      int scrubberBuilds = 0;
      int indicatorBuilds = 0;

      final notifier = TestVideoPlayerNotifier(testSources, baseState);

      await tester.pumpWidget(
        createWidgetUnderTest(
          notifier: notifier,
          child: Column(
            children: [
              Builder(
                builder: (context) {
                  scrubberBuilds++;
                  return PlayerTimelineScrubber(
                    sources: testSources,
                    onSeek: (_) {},
                  );
                },
              ),
              Builder(
                builder: (context) {
                  indicatorBuilds++;
                  return PlayerTimeIndicator(sources: testSources);
                },
              ),
            ],
          ),
        ),
      );

      expect(scrubberBuilds, equals(1));
      expect(indicatorBuilds, equals(1));

      // Toggle playing state (position does NOT change)
      notifier.setIsPlaying(false);
      await tester.pump();

      // Parent builders should not have rebuilt
      expect(scrubberBuilds, equals(1));
      expect(indicatorBuilds, equals(1));

      // Now change position
      notifier.setPositionAndDuration(const Duration(minutes: 6), const Duration(minutes: 30));
      await tester.pump();

      // Sub-widgets update correctly
      expect(find.text('06:00 / 30:00'), findsOneWidget);
    });
  });
}
