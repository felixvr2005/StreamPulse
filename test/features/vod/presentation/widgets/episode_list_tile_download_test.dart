import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/downloads/domain/entities/download_item.dart';
import 'package:iptv_stream_app/features/downloads/presentation/providers/downloads_providers.dart';
import 'package:iptv_stream_app/features/downloads/presentation/providers/downloads_state.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/episode_entity.dart';
import 'package:iptv_stream_app/features/vod/presentation/widgets/episode_list_tile.dart';
import 'package:iptv_stream_app/features/vod/presentation/widgets/media_download_action_button.dart';

class _FakeDownloadsNotifier extends DownloadsNotifier {
  final List<DownloadItem> enqueued = [];

  @override
  DownloadsState build() => const DownloadsState();

  @override
  Future<void> enqueueDownload(DownloadItem item) async {
    enqueued.add(item);
  }
}

void main() {
  testWidgets('EpisodeListTile displays download action button and triggers download', (tester) async {
    final fakeNotifier = _FakeDownloadsNotifier();
    const episode = EpisodeEntity(
      id: 'ep_101',
      title: 'Pilot',
      episodeNumber: 1,
      seasonNumber: 1,
      durationMinutes: 45,
      streamUrl: 'https://stream.server.com/series/s1e1.mp4',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          downloadsNotifierProvider.overrideWith(() => fakeNotifier),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: EpisodeListTile(
              episode: episode,
              seriesTitle: 'Breaking Bad',
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify title and duration
    expect(find.text('1. Pilot'), findsOneWidget);
    expect(find.text('45 min'), findsOneWidget);

    // Verify MediaDownloadActionButton presence
    expect(find.byType(MediaDownloadActionButton), findsOneWidget);
    expect(find.byIcon(Icons.download_rounded), findsOneWidget);

    // Tap download button
    await tester.tap(find.byIcon(Icons.download_rounded));
    await tester.pumpAndSettle();

    // Verify download was enqueued
    expect(fakeNotifier.enqueued.length, equals(1));
    final item = fakeNotifier.enqueued.first;
    expect(item.id, equals('episode_ep_101'));
    expect(item.url, equals(episode.streamUrl));
    expect(item.title, contains('Breaking Bad - T1:E1 Pilot'));
    expect(item.mediaType, equals('episode'));
  });
}
