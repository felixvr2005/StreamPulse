import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/ai_core/domain/services/ai_network_healer.dart';
import 'package:iptv_stream_app/features/ai_core/presentation/providers/ai_controller_provider.dart';
import 'package:iptv_stream_app/features/vod/data/services/platform_catalog_service.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';
import 'package:iptv_stream_app/features/vod/presentation/helpers/player_launch_coordinator.dart';
import 'package:iptv_stream_app/features/vod/presentation/screens/details_screen.dart';
import 'package:iptv_stream_app/features/vod/presentation/screens/vod_player_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

class MockPlatformCatalogService extends Mock implements PlatformCatalogService {}

class MockDio extends Mock implements Dio {}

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

  setUpAll(() {
    WebViewPlatform.instance = FakeWebViewPlatform();
  });

  group('Phase 3: DetailsScreen Predictive VOD Pre-fetching Tests', () {
    late MockPlatformCatalogService mockCatalogService;
    late MockDio mockDio;

    setUp(() {
      PlayerLaunchCoordinator.instance.resetForTest();
      mockCatalogService = MockPlatformCatalogService();
      mockDio = MockDio();

      when(() => mockDio.head(any(), cancelToken: any(named: 'cancelToken'))).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 200,
        ),
      );
      when(() => mockDio.get<String>(
            any(),
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          )).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 200,
          data: '<html><body><video></video>${' ' * 150}</body></html>',
        ),
      );
    });

    testWidgets('predictively resolves IMDb ID and fires background health check on initState',
        (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      const media = MediaEntity(
        id: 'tmdb:550',
        title: 'Fight Club',
        type: MediaType.movie,
        platform: PlatformBadge.netflix,
      );

      when(() => mockCatalogService.resolveImdbId(media))
          .thenAnswer((_) async => 'tt0137523');
      when(() => mockCatalogService.fetchClearLogoUrl(media))
          .thenAnswer((_) async => null);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            platformCatalogServiceProvider.overrideWithValue(mockCatalogService),
            aiNetworkHealerProvider.overrideWithValue(AiNetworkHealer(dio: mockDio)),
          ],
          child: MaterialApp(
            home: DetailsScreen(
              media: media,
              dioClient: mockDio,
            ),
          ),
        ),
      );

      // Verify that resolveImdbId was immediately triggered
      verify(() => mockCatalogService.resolveImdbId(media)).called(1);

      // Allow background pre-fetch and Dio health check to complete
      await tester.pump(const Duration(milliseconds: 100));

      // Verify health check HEAD request to primary Castellano VOD server
      verify(() => mockDio.head(
            'https://embed69.org/f/tt0137523',
            cancelToken: any(named: 'cancelToken'),
          )).called(1);

      // Trigger play button: since IMDb ID is pre-fetched, it should navigate immediately
      // without displaying the loading SnackBar.
      final playButton = find.text('Reproducir');
      expect(playButton, findsOneWidget);
      await tester.tap(playButton);
      await tester.pump();

      // SnackBar should NOT be shown
      expect(find.byType(SnackBar), findsNothing);

      // Complete navigation transition
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(VodPlayerScreen), findsOneWidget);
    });

    testWidgets('shows loading SnackBar if IMDb ID was not yet pre-resolved when play is pressed',
        (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      const media = MediaEntity(
        id: 'tmdb:999',
        title: 'Unresolved Movie',
        type: MediaType.movie,
        platform: PlatformBadge.primeVideo,
      );

      when(() => mockCatalogService.resolveImdbId(media)).thenAnswer(
        (_) async {
          await Future.delayed(const Duration(milliseconds: 300));
          return 'tt0999999';
        },
      );
      when(() => mockCatalogService.fetchClearLogoUrl(media))
          .thenAnswer((_) async => null);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            platformCatalogServiceProvider.overrideWithValue(mockCatalogService),
            aiNetworkHealerProvider.overrideWithValue(AiNetworkHealer(dio: mockDio)),
          ],
          child: MaterialApp(
            home: DetailsScreen(
              media: media,
              dioClient: mockDio,
            ),
          ),
        ),
      );

      // Immediately tap play before background resolution finishes
      final playButton = find.text('Reproducir');
      expect(playButton, findsOneWidget);
      await tester.tap(playButton);
      await tester.pump();

      // SnackBar SHOULD be displayed when not yet pre-resolved
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Iniciando "Unresolved Movie"...'), findsOneWidget);

      // Let pending delayed resolution complete
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    });
  });
}
