import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/favorites/data/services/playback_progress_buffer.dart';
import 'package:iptv_stream_app/features/favorites/domain/entities/continue_watching_item.dart';
import 'package:iptv_stream_app/features/favorites/presentation/providers/continue_watching_provider.dart';
import 'package:iptv_stream_app/features/profiles/data/models/user_profile.dart';
import 'package:iptv_stream_app/features/profiles/presentation/providers/profile_providers.dart';

class FakeCurrentProfileNotifier extends CurrentProfileNotifier {
  final UserProfile? _profile;
  FakeCurrentProfileNotifier(this._profile);

  @override
  UserProfile? build() => _profile;
}

void main() {
  group('Prompt 86: continueWatchingProvider Tests', () {
    late UserProfile profileA;
    late UserProfile profileB;

    setUp(() {
      profileA = UserProfile()
        ..id = 1
        ..profileId = 'profile-a'
        ..name = 'Alice'
        ..avatarColor = 0xFF123456
        ..createdAt = DateTime(2026, 1, 1);

      profileB = UserProfile()
        ..id = 2
        ..profileId = 'profile-b'
        ..name = 'Bob'
        ..avatarColor = 0xFF654321
        ..createdAt = DateTime(2026, 1, 1);
    });

    test('discards items with positionInSeconds <= 5 (accidental opens)', () async {
      final items = [
        ContinueWatchingItem(
          streamUrl: 'https://test.com/accidental1.m3u8',
          title: 'Accidental 1',
          positionInSeconds: 3,
          durationInSeconds: 1000,
          profileId: 'profile-a',
          updatedAt: DateTime(2026, 11, 20, 10, 0),
        ),
        ContinueWatchingItem(
          streamUrl: 'https://test.com/accidental2.m3u8',
          title: 'Accidental 2',
          positionInSeconds: 5, // Exactly 5 seconds threshold
          durationInSeconds: 1000,
          profileId: 'profile-a',
          updatedAt: DateTime(2026, 11, 20, 10, 1),
        ),
        ContinueWatchingItem(
          streamUrl: 'https://test.com/valid.m3u8',
          title: 'Valid Stream',
          positionInSeconds: 6, // > 5 seconds
          durationInSeconds: 1000,
          profileId: 'profile-a',
          updatedAt: DateTime(2026, 11, 20, 10, 2),
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          currentProfileProvider.overrideWith(() => FakeCurrentProfileNotifier(profileA)),
          continueWatchingRawItemsProvider.overrideWith((ref) => items),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(continueWatchingProvider.future);

      expect(result.length, 1);
      expect(result.first.streamUrl, 'https://test.com/valid.m3u8');
      expect(result.first.positionInSeconds, 6);
    });

    test('isolates items by active profileId', () async {
      final items = [
        ContinueWatchingItem(
          streamUrl: 'https://test.com/alice1.m3u8',
          title: 'Alice Series',
          positionInSeconds: 500,
          durationInSeconds: 2000,
          profileId: 'profile-a',
          updatedAt: DateTime(2026, 11, 20, 10, 0),
        ),
        ContinueWatchingItem(
          streamUrl: 'https://test.com/bob1.m3u8',
          title: 'Bob Movie',
          positionInSeconds: 900,
          durationInSeconds: 5000,
          profileId: 'profile-b',
          updatedAt: DateTime(2026, 11, 20, 10, 5),
        ),
      ];

      // When profileA is active
      final containerA = ProviderContainer(
        overrides: [
          currentProfileProvider.overrideWith(() => FakeCurrentProfileNotifier(profileA)),
          continueWatchingRawItemsProvider.overrideWith((ref) => items),
        ],
      );
      addTearDown(containerA.dispose);

      final resultA = await containerA.read(continueWatchingProvider.future);
      expect(resultA.length, 1);
      expect(resultA.first.streamUrl, 'https://test.com/alice1.m3u8');
      expect(resultA.first.profileId, 'profile-a');

      // When profileB is active
      final containerB = ProviderContainer(
        overrides: [
          currentProfileProvider.overrideWith(() => FakeCurrentProfileNotifier(profileB)),
          continueWatchingRawItemsProvider.overrideWith((ref) => items),
        ],
      );
      addTearDown(containerB.dispose);

      final resultB = await containerB.read(continueWatchingProvider.future);
      expect(resultB.length, 1);
      expect(resultB.first.streamUrl, 'https://test.com/bob1.m3u8');
      expect(resultB.first.profileId, 'profile-b');
    });

    test('with ContinueWatchingFilter.moveToEnd: moves completed items to the end, ordered by updatedAt DESC', () async {
      // 2 active items + 2 completed items
      final activeOld = ContinueWatchingItem(
        streamUrl: 'https://test.com/active_old.m3u8',
        title: 'Active Older',
        positionInSeconds: 200,
        durationInSeconds: 1000, // 20%
        profileId: 'profile-a',
        updatedAt: DateTime(2026, 11, 20, 10, 0),
      );

      final activeNew = ContinueWatchingItem(
        streamUrl: 'https://test.com/active_new.m3u8',
        title: 'Active Newer',
        positionInSeconds: 500,
        durationInSeconds: 1000, // 50%
        profileId: 'profile-a',
        updatedAt: DateTime(2026, 11, 20, 11, 0),
      );

      final completedNew = ContinueWatchingItem(
        streamUrl: 'https://test.com/completed_new.m3u8',
        title: 'Completed Newer',
        positionInSeconds: 985,
        durationInSeconds: 1000, // 98.5% -> completed
        profileId: 'profile-a',
        updatedAt: DateTime(2026, 11, 20, 12, 0),
      );

      final completedOld = ContinueWatchingItem(
        streamUrl: 'https://test.com/completed_old.m3u8',
        title: 'Completed Older',
        positionInSeconds: 1000,
        durationInSeconds: 1000, // 100% -> completed
        profileId: 'profile-a',
        updatedAt: DateTime(2026, 11, 20, 9, 0),
      );

      final items = [completedNew, activeOld, completedOld, activeNew];

      final container = ProviderContainer(
        overrides: [
          currentProfileProvider.overrideWith(() => FakeCurrentProfileNotifier(profileA)),
          continueWatchingRawItemsProvider.overrideWith((ref) => items),
          continueWatchingFilterProvider.overrideWith((ref) => ContinueWatchingFilter.moveToEnd),
        ],
      );
      addTearDown(container.dispose);

      final list = await container.read(continueWatchingProvider.future);

      // Expected order:
      // Active items first by updatedAt DESC: activeNew (11:00), activeOld (10:00)
      // Completed items at the end by updatedAt DESC: completedNew (12:00), completedOld (09:00)
      expect(list.length, 4);
      expect(list[0].streamUrl, activeNew.streamUrl);
      expect(list[1].streamUrl, activeOld.streamUrl);
      expect(list[2].streamUrl, completedNew.streamUrl);
      expect(list[3].streamUrl, completedOld.streamUrl);

      expect(list[0].isCompleted, isFalse);
      expect(list[1].isCompleted, isFalse);
      expect(list[2].isCompleted, isTrue);
      expect(list[3].isCompleted, isTrue);
    });

    test('with ContinueWatchingFilter.hideCompleted: hides completed items completely', () async {
      final activeItem = ContinueWatchingItem(
        streamUrl: 'https://test.com/active.m3u8',
        title: 'Active Movie',
        positionInSeconds: 600,
        durationInSeconds: 2000, // 30%
        profileId: 'profile-a',
        updatedAt: DateTime(2026, 11, 20, 10, 0),
      );

      final completedItem = ContinueWatchingItem(
        streamUrl: 'https://test.com/completed.m3u8',
        title: 'Completed Movie',
        positionInSeconds: 990,
        durationInSeconds: 1000, // 99%
        profileId: 'profile-a',
        updatedAt: DateTime(2026, 11, 20, 11, 0),
      );

      final container = ProviderContainer(
        overrides: [
          currentProfileProvider.overrideWith(() => FakeCurrentProfileNotifier(profileA)),
          continueWatchingRawItemsProvider.overrideWith((ref) => [activeItem, completedItem]),
          continueWatchingFilterProvider.overrideWith((ref) => ContinueWatchingFilter.hideCompleted),
        ],
      );
      addTearDown(container.dispose);

      final list = await container.read(continueWatchingProvider.future);

      expect(list.length, 1);
      expect(list.first.streamUrl, activeItem.streamUrl);
      expect(list.any((e) => e.isCompleted), isFalse);
    });

    test('watchProgressItemForUrlProvider reactively returns item from buffer or persistent state', () async {
      const targetUrl = 'https://test.com/game_of_thrones_ep1.m3u8';
      final buffer = PlaybackProgressBuffer();
      addTearDown(buffer.dispose);

      final initialItem = ContinueWatchingItem(
        streamUrl: targetUrl,
        title: 'Game of Thrones T1:E1',
        positionInSeconds: 600,
        durationInSeconds: 3600,
        profileId: 'profile-a',
        updatedAt: DateTime(2026, 11, 20, 10, 0),
      );

      final container = ProviderContainer(
        overrides: [
          playbackProgressBufferProvider.overrideWithValue(buffer),
          continueWatchingRawItemsProvider.overrideWith((ref) => [initialItem]),
        ],
      );
      addTearDown(container.dispose);

      // 1. Initial read resolves persisted state
      final itemBefore = await container.read(watchProgressItemForUrlProvider(targetUrl).future);
      expect(itemBefore, isNotNull);
      expect(itemBefore!.positionInSeconds, 600);

      // 2. Buffer records live playback progress
      buffer.recordProgress(
        streamUrl: targetUrl,
        title: 'Game of Thrones T1:E1',
        positionInSeconds: 950,
        durationInSeconds: 3600,
        profileId: 'profile-a',
      );

      // 3. Provider emits updated in-memory buffered state
      final itemAfter = await container.read(watchProgressItemForUrlProvider(targetUrl).future);
      expect(itemAfter, isNotNull);
      expect(itemAfter!.positionInSeconds, 950);
    });
  });
}

