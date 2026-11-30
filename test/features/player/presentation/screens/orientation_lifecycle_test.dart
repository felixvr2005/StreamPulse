import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/ai_core/domain/services/ai_network_healer.dart';
import 'package:iptv_stream_app/features/ai_core/presentation/providers/ai_controller_provider.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';
import 'package:iptv_stream_app/features/player/presentation/providers/video_player_notifier.dart';
import 'package:iptv_stream_app/features/player/presentation/providers/video_player_state.dart';
import 'package:iptv_stream_app/features/player/presentation/screens/video_player_screen.dart';
import 'package:iptv_stream_app/features/vod/presentation/screens/vod_player_screen.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:mocktail/mocktail.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

class MockPlayer extends Mock implements Player {}
class MockVideoController extends Mock implements VideoController {}
class MockDio extends Mock implements Dio {}

class FakePlayerStream extends Fake implements PlayerStream {
  @override
  Stream<bool> get playing => const Stream.empty();
  @override
  Stream<bool> get completed => const Stream.empty();
  @override
  Stream<Duration> get position => const Stream.empty();
  @override
  Stream<Duration> get duration => const Stream.empty();
  @override
  Stream<Duration> get buffer => const Stream.empty();
  @override
  Stream<double> get bufferingPercentage => const Stream.empty();
  @override
  Stream<bool> get buffering => const Stream.empty();
  @override
  Stream<double> get volume => const Stream.empty();
  @override
  Stream<double> get rate => const Stream.empty();
  @override
  Stream<double> get pitch => const Stream.empty();
  @override
  Stream<VideoParams> get videoParams => const Stream.empty();
  @override
  Stream<int?> get width => const Stream.empty();
  @override
  Stream<int?> get height => const Stream.empty();
  @override
  Stream<List<String>> get subtitle => const Stream.empty();
  @override
  Stream<Tracks> get tracks => const Stream.empty();
  @override
  Stream<Track> get track => const Stream.empty();
  @override
  Stream<String> get error => const Stream.empty();
}

class TestVideoPlayerNotifier extends VideoPlayerNotifier {
  final VideoPlayerState initialState;
  TestVideoPlayerNotifier(super.sources, this.initialState);

  @override
  VideoPlayerState build() => initialState;
}

class FakeWebViewController extends PlatformWebViewController {
  FakeWebViewController(super.params) : super.implementation();
  @override
  Future<void> loadRequest(LoadRequestParams params) async {}
  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {}
  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}
  @override
  Future<void> setPlatformNavigationDelegate(PlatformNavigationDelegate handler) async {}
  @override
  Future<void> setUserAgent(String? userAgent) async {}
  @override
  Future<void> setBackgroundColor(Color color) async {}
  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams javaScriptChannelParams) async {}
  @override
  Future<void> runJavaScript(String javaScript) async {}
  @override
  Future<Object> runJavaScriptReturningResult(String javaScript) async => '';
}

class FakeWebViewWidget extends PlatformWebViewWidget {
  FakeWebViewWidget(super.params) : super.implementation();
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class FakePlatformNavigationDelegate extends PlatformNavigationDelegate {
  FakePlatformNavigationDelegate(super.params) : super.implementation();
  @override
  Future<void> setOnNavigationRequest(NavigationRequestCallback onNavigationRequest) async {}
  @override
  Future<void> setOnPageStarted(PageEventCallback onPageStarted) async {}
  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async {}
  @override
  Future<void> setOnWebResourceError(WebResourceErrorCallback onWebResourceError) async {}
}

class FakeWebViewPlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) => FakeWebViewController(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => FakeWebViewWidget(params);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) => FakePlatformNavigationDelegate(params);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> systemUiCalls;

  setUpAll(() {
    WebViewPlatform.instance = FakeWebViewPlatform();
  });

  setUp(() {
    systemUiCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      systemUiCalls.add(call);
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  group('Orientation and SystemUiMode Symmetrical Lifecycle Tests (TDD)', () {
    testWidgets('VideoPlayerScreen applies immersiveSticky on enter and edgeToEdge + portraitUp on dispose', (tester) async {
      // Arrange
      const sources = [
        StreamSource(url: 'https://test.stream/live.m3u8', label: 'Primary'),
      ];
      final mockPlayer = MockPlayer();
      final mockController = MockVideoController();
      final fakeStream = FakePlayerStream();
      when(() => mockPlayer.state).thenReturn(const PlayerState());
      when(() => mockPlayer.stream).thenReturn(fakeStream);
      when(() => mockController.player).thenReturn(mockPlayer);
      when(() => mockController.id).thenReturn(ValueNotifier<int?>(null));
      when(() => mockController.rect).thenReturn(ValueNotifier<Rect?>(null));
      when(() => mockController.notifier).thenReturn(ValueNotifier<PlatformVideoController?>(null));
      when(() => mockController.waitUntilFirstFrameRendered).thenAnswer((_) async {});
      when(() => mockPlayer.dispose()).thenAnswer((_) async {});
      when(() => mockPlayer.stop()).thenAnswer((_) async {});
      final state = VideoPlayerState(
        player: mockPlayer,
        controller: mockController,
        sources: sources,
      );

      // Act: Mount VideoPlayerScreen
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            videoPlayerFamilyProvider(sources).overrideWith(() => TestVideoPlayerNotifier(sources, state)),
          ],
          child: const MaterialApp(
            home: VideoPlayerScreen(
              title: 'Canal Central HD',
              sources: sources,
            ),
          ),
        ),
      );
      await tester.pump();

      // Assert enter calls
      final hasEnteredImmersive = systemUiCalls.any((call) =>
          call.method == 'SystemChrome.setEnabledSystemUIMode' &&
          call.arguments.toString().contains('immersiveSticky'));
      expect(hasEnteredImmersive, isTrue);

      // Act: Dispose by replacing widget tree
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('Exited'))),
      );
      await tester.pump(const Duration(milliseconds: 100));

      // Assert exit calls: edgeToEdge and portraitUp
      final hasExitedEdgeToEdge = systemUiCalls.any((call) =>
          call.method == 'SystemChrome.setEnabledSystemUIMode' &&
          call.arguments.toString().contains('edgeToEdge'));
      expect(hasExitedEdgeToEdge, isTrue);

      final hasExitedPortraitUp = systemUiCalls.any((call) =>
          call.method == 'SystemChrome.setPreferredOrientations' &&
          call.arguments.toString().contains('DeviceOrientation.portraitUp'));
      expect(hasExitedPortraitUp, isTrue);
    });

    testWidgets('VodPlayerScreen applies immersiveSticky on enter and edgeToEdge + portraitUp on dispose', (tester) async {
      final mockDio = MockDio();
      when(() => mockDio.get<String>(
            any(),
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: ''),
            statusCode: 200,
            data: '<html><body><video></video>${' ' * 150}</body></html>',
          ));
      // Act: Mount VodPlayerScreen
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            aiNetworkHealerProvider.overrideWithValue(AiNetworkHealer(dio: mockDio)),
          ],
          child: const MaterialApp(
            home: VodPlayerScreen(
              title: 'Inception',
              imdbId: 'tt1375666',
            ),
          ),
        ),
      );
      await tester.pump();

      // Assert enter calls: immersiveSticky
      final hasEnteredImmersive = systemUiCalls.any((call) =>
          call.method == 'SystemChrome.setEnabledSystemUIMode' &&
          call.arguments.toString().contains('immersiveSticky'));
      expect(hasEnteredImmersive, isTrue);

      // Act: Dispose
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('Exited'))),
      );
      await tester.pump();

      // Assert exit calls: edgeToEdge and portraitUp
      final hasExitedEdgeToEdge = systemUiCalls.any((call) =>
          call.method == 'SystemChrome.setEnabledSystemUIMode' &&
          call.arguments.toString().contains('edgeToEdge'));
      expect(hasExitedEdgeToEdge, isTrue);

      final hasExitedPortraitUp = systemUiCalls.any((call) =>
          call.method == 'SystemChrome.setPreferredOrientations' &&
          call.arguments.toString().contains('DeviceOrientation.portraitUp'));
      expect(hasExitedPortraitUp, isTrue);
    });
  });

  group('SafeArea and Edge-To-Edge Layout Tests (TDD)', () {
    testWidgets('In VodPlayerScreen, WebViewWidget is not wrapped in SafeArea (fills edge-to-edge)', (tester) async {
      final mockDio = MockDio();
      when(() => mockDio.get<String>(
            any(),
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(path: ''),
            statusCode: 200,
            data: '<html><body><video></video>${' ' * 150}</body></html>',
          ));
      // Arrange
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            aiNetworkHealerProvider.overrideWithValue(AiNetworkHealer(dio: mockDio)),
          ],
          child: const MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(
                padding: EdgeInsets.only(top: 59, bottom: 34, left: 44, right: 44),
                viewPadding: EdgeInsets.only(top: 59, bottom: 34, left: 44, right: 44),
                size: Size(844, 390),
              ),
              child: VodPlayerScreen(
                title: 'Interstellar',
                imdbId: 'tt0816692',
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Assert: Find WebViewWidget
      final webViewFinder = find.byType(WebViewWidget);
      expect(webViewFinder, findsOneWidget);

      // Verify that WebViewWidget is directly in Stack, not inside a SafeArea ancestor within the player body
      final safeAreaParent = find.ancestor(
        of: webViewFinder,
        matching: find.byType(SafeArea),
      );
      expect(safeAreaParent, findsNothing);
    });
  });
}
