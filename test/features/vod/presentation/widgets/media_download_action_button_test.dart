import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/downloads/domain/entities/download_item.dart';
import 'package:iptv_stream_app/features/downloads/presentation/providers/downloads_providers.dart';
import 'package:iptv_stream_app/features/downloads/presentation/providers/downloads_state.dart';
import 'package:iptv_stream_app/features/vod/presentation/widgets/media_download_action_button.dart';

class FakeDownloadsNotifier extends DownloadsNotifier {
  final DownloadsState _initial;
  final List<DownloadItem> enqueuedItems = [];
  final List<String> resumedIds = [];
  final List<String> pausedIds = [];
  final List<String> deletedIds = [];

  FakeDownloadsNotifier([this._initial = const DownloadsState()]);

  @override
  DownloadsState build() => _initial;

  @override
  Future<void> enqueueDownload(DownloadItem item) async {
    enqueuedItems.add(item);
  }

  @override
  Future<void> resumeDownload(String id) async {
    resumedIds.add(id);
  }

  @override
  Future<void> pauseDownload(String id) async {
    pausedIds.add(id);
  }

  @override
  Future<void> deleteDownload(String id) async {
    deletedIds.add(id);
  }
}

void main() {
  Widget buildTestableWidget({
    required Widget child,
    required FakeDownloadsNotifier notifier,
  }) {
    return ProviderScope(
      overrides: [
        downloadsNotifierProvider.overrideWith(() => notifier),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Center(child: child),
        ),
      ),
    );
  }

  group('MediaDownloadActionButton Widget Tests', () {
    const testId = 'media_123';
    const testUrl = 'https://stream.provider.com/vod/movie_123.mp4';
    const testTitle = 'Inception (2010)';
    const testPoster = 'https://image.tmdb.org/t/p/w500/inception.jpg';

    testWidgets('renders idle download button in compact mode with download icon and tooltip', (tester) async {
      // Arrange
      final notifier = FakeDownloadsNotifier();

      // Act
      await tester.pumpWidget(
        buildTestableWidget(
          notifier: notifier,
          child: const MediaDownloadActionButton(
            id: testId,
            url: testUrl,
            title: testTitle,
            posterUrl: testPoster,
            isCompact: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.download_rounded), findsOneWidget);
      expect(find.byTooltip('Descargar'), findsOneWidget);
    });

    testWidgets('renders idle download button in full expanded mode with text label', (tester) async {
      // Arrange
      final notifier = FakeDownloadsNotifier();

      // Act
      await tester.pumpWidget(
        buildTestableWidget(
          notifier: notifier,
          child: const MediaDownloadActionButton(
            id: testId,
            url: testUrl,
            title: testTitle,
            isCompact: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Descargar'), findsOneWidget);
      expect(find.byIcon(Icons.download_rounded), findsOneWidget);
    });

    testWidgets('triggers enqueueDownload and invokes callback when tapped in idle state', (tester) async {
      // Arrange
      final notifier = FakeDownloadsNotifier();
      bool callbackFired = false;

      // Act
      await tester.pumpWidget(
        buildTestableWidget(
          notifier: notifier,
          child: MediaDownloadActionButton(
            id: testId,
            url: testUrl,
            title: testTitle,
            posterUrl: testPoster,
            mediaType: 'movie',
            onDownloadStarted: () => callbackFired = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(MediaDownloadActionButton));
      await tester.pumpAndSettle();

      // Assert
      expect(callbackFired, isTrue);
      expect(notifier.enqueuedItems.length, equals(1));
      final enqueued = notifier.enqueuedItems.first;
      expect(enqueued.id, equals(testId));
      expect(enqueued.url, equals(testUrl));
      expect(enqueued.title, equals(testTitle));
      expect(enqueued.posterUrl, equals(testPoster));
      expect(enqueued.mediaType, equals('movie'));
    });

    testWidgets('renders active progress indicator when status is downloading', (tester) async {
      // Arrange
      const downloadingItem = DownloadItem(
        id: testId,
        url: testUrl,
        title: testTitle,
        status: DownloadStatus.downloading,
        totalBytes: 1000,
        downloadedBytes: 450,
      );
      final notifier = FakeDownloadsNotifier(
        const DownloadsState(downloads: [downloadingItem]),
      );

      // Act
      await tester.pumpWidget(
        buildTestableWidget(
          notifier: notifier,
          child: const MediaDownloadActionButton(
            id: testId,
            url: testUrl,
            title: testTitle,
            isCompact: false,
          ),
        ),
      );
      await tester.pump();

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.textContaining('45%'), findsOneWidget);
    });

    testWidgets('renders completed state with checkmark icon when item is downloaded', (tester) async {
      // Arrange
      const completedItem = DownloadItem(
        id: testId,
        url: testUrl,
        title: testTitle,
        status: DownloadStatus.completed,
        totalBytes: 5000,
        downloadedBytes: 5000,
      );
      final notifier = FakeDownloadsNotifier(
        const DownloadsState(downloads: [completedItem]),
      );

      // Act
      await tester.pumpWidget(
        buildTestableWidget(
          notifier: notifier,
          child: const MediaDownloadActionButton(
            id: testId,
            url: testUrl,
            title: testTitle,
            isCompact: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.download_done_rounded), findsOneWidget);
      expect(find.text('Descargado'), findsOneWidget);
    });

    testWidgets('renders paused state and allows resume on tap', (tester) async {
      // Arrange
      const pausedItem = DownloadItem(
        id: testId,
        url: testUrl,
        title: testTitle,
        status: DownloadStatus.paused,
        totalBytes: 1000,
        downloadedBytes: 300,
      );
      final notifier = FakeDownloadsNotifier(
        const DownloadsState(downloads: [pausedItem]),
      );

      // Act
      await tester.pumpWidget(
        buildTestableWidget(
          notifier: notifier,
          child: const MediaDownloadActionButton(
            id: testId,
            url: testUrl,
            title: testTitle,
            isCompact: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert paused visual
      expect(find.byIcon(Icons.pause_circle_outline_rounded), findsOneWidget);

      // Act: tap to resume
      await tester.tap(find.byType(MediaDownloadActionButton));
      await tester.pumpAndSettle();

      // Assert
      expect(notifier.resumedIds, contains(testId));
    });

    testWidgets('renders failed state with error/retry icon and tooltip', (tester) async {
      // Arrange
      const failedItem = DownloadItem(
        id: testId,
        url: testUrl,
        title: testTitle,
        status: DownloadStatus.failed,
        failureReason: 'Error de conexión HTTP 504',
      );
      final notifier = FakeDownloadsNotifier(
        const DownloadsState(downloads: [failedItem]),
      );

      // Act
      await tester.pumpWidget(
        buildTestableWidget(
          notifier: notifier,
          child: const MediaDownloadActionButton(
            id: testId,
            url: testUrl,
            title: testTitle,
            isCompact: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
      expect(find.byTooltip('Reintentar descarga'), findsOneWidget);
    });
  });
}
