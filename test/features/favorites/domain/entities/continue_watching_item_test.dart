import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/favorites/domain/entities/continue_watching_item.dart';

void main() {
  group('Prompt 86: ContinueWatchingItem Value Object & Calculations', () {
    final testDate = DateTime(2026, 11, 20, 12, 0, 0);

    test('verifies architectural constants', () {
      expect(kCompletionThreshold, 0.98);
      expect(kMinActivePositionSeconds, 5);
      expect(ContinueWatchingFilter.values, contains(ContinueWatchingFilter.moveToEnd));
      expect(ContinueWatchingFilter.values, contains(ContinueWatchingFilter.hideCompleted));
    });

    group('progressFraction and isCompleted calculations', () {
      test('returns 0.0 when duration is zero or negative', () {
        final itemZero = ContinueWatchingItem(
          streamUrl: 'https://test.com/stream1.m3u8',
          title: 'Directo F1',
          positionInSeconds: 100,
          durationInSeconds: 0,
          updatedAt: testDate,
        );
        expect(itemZero.progressFraction, 0.0);
        expect(itemZero.isCompleted, isFalse);

        final itemNeg = itemZero.copyWith(durationInSeconds: -50);
        expect(itemNeg.progressFraction, 0.0);
        expect(itemNeg.isCompleted, isFalse);
      });

      test('clamps negative position to 0.0 fraction', () {
        final item = ContinueWatchingItem(
          streamUrl: 'https://test.com/stream1.m3u8',
          title: 'Directo F1',
          positionInSeconds: -10,
          durationInSeconds: 1000,
          updatedAt: testDate,
        );
        expect(item.progressFraction, 0.0);
        expect(item.isCompleted, isFalse);
      });

      test('evaluates millimetric threshold at 97.9% (not completed)', () {
        // position = 979, duration = 1000 -> 97.9% (< 98.0%)
        final item = ContinueWatchingItem(
          streamUrl: 'https://test.com/stream1.m3u8',
          title: 'Película Interstellar',
          positionInSeconds: 979,
          durationInSeconds: 1000,
          updatedAt: testDate,
        );
        expect(item.progressFraction, closeTo(0.979, 0.0001));
        expect(item.isCompleted, isFalse);
      });

      test('evaluates millimetric threshold at exactly 98.0% (completed)', () {
        // position = 980, duration = 1000 -> 98.0% (>= 98.0%)
        final item = ContinueWatchingItem(
          streamUrl: 'https://test.com/stream1.m3u8',
          title: 'Película Interstellar',
          positionInSeconds: 980,
          durationInSeconds: 1000,
          updatedAt: testDate,
        );
        expect(item.progressFraction, closeTo(0.980, 0.0001));
        expect(item.isCompleted, isTrue);
      });

      test('clamps progressFraction to 1.0 when position exceeds duration', () {
        // position = 1050, duration = 1000 -> clamped to 1.0, isCompleted = true
        final item = ContinueWatchingItem(
          streamUrl: 'https://test.com/stream1.m3u8',
          title: 'Película Interstellar',
          positionInSeconds: 1050,
          durationInSeconds: 1000,
          updatedAt: testDate,
        );
        expect(item.progressFraction, 1.0);
        expect(item.isCompleted, isTrue);
      });
    });

    group('progressPercentage calculation', () {
      test('calculates correct integer percentage 0 to 100', () {
        final item0 = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 0,
          durationInSeconds: 1000,
          updatedAt: testDate,
        );
        expect(item0.progressPercentage, 0);

        final itemHalf = item0.copyWith(positionInSeconds: 500);
        expect(itemHalf.progressPercentage, 50);

        final item98 = item0.copyWith(positionInSeconds: 980);
        expect(item98.progressPercentage, 98);

        final itemFull = item0.copyWith(positionInSeconds: 1000);
        expect(itemFull.progressPercentage, 100);

        final itemOver = item0.copyWith(positionInSeconds: 1200);
        expect(itemOver.progressPercentage, 100);
      });
    });

    group('remainingSeconds calculation', () {
      test('computes exact remaining seconds', () {
        final item = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 300,
          durationInSeconds: 1000,
          updatedAt: testDate,
        );
        expect(item.remainingSeconds, 700);
      });

      test('returns 0 when position exceeds duration', () {
        final item = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 1200,
          durationInSeconds: 1000,
          updatedAt: testDate,
        );
        expect(item.remainingSeconds, 0);
      });
    });

    group('formattedRemaining time string', () {
      test('returns "Completado" if isCompleted is true', () {
        final itemCompleted = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 985,
          durationInSeconds: 1000,
          updatedAt: testDate,
        );
        expect(itemCompleted.isCompleted, isTrue);
        expect(itemCompleted.formattedRemaining, 'Completado');
      });

      test('formats remaining hours and minutes when remaining >= 3600 seconds', () {
        // 1h 15m remaining: duration 7200, position 2700 -> remaining 4500 (1h 15m)
        final item1h15m = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 2700,
          durationInSeconds: 7200,
          updatedAt: testDate,
        );
        expect(item1h15m.formattedRemaining, 'Queda 1h 15m');

        // 2h exact remaining: duration 7200, position 0 -> remaining 7200 (2h 0m)
        final item2h = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 0,
          durationInSeconds: 7200,
          updatedAt: testDate,
        );
        expect(item2h.formattedRemaining, 'Quedan 2h');

        // 2h 30m remaining: duration 10000, position 1000 -> remaining 9000 (2h 30m)
        final item2h30m = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 1000,
          durationInSeconds: 10000,
          updatedAt: testDate,
        );
        expect(item2h30m.formattedRemaining, 'Quedan 2h 30m');

        // 1h exact remaining: duration 3600, position 0 -> remaining 3600 (1h 0m)
        final item1h = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 0,
          durationInSeconds: 3600,
          updatedAt: testDate,
        );
        expect(item1h.formattedRemaining, 'Queda 1h');
      });

      test('formats remaining minutes when remaining >= 60 and < 3600 seconds', () {
        // 14 min remaining: duration 1000, position 160 -> remaining 840s (14 min)
        final item14m = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 160,
          durationInSeconds: 1000,
          updatedAt: testDate,
        );
        expect(item14m.formattedRemaining, 'Quedan 14 min');

        // 1 min remaining: duration 1000, position 940 -> remaining 60s (1 min)
        // Note: 940/1000 = 94.0%, not completed yet (threshold is 98.0%)
        final item1m = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 940,
          durationInSeconds: 1000,
          updatedAt: testDate,
        );
        expect(item1m.formattedRemaining, 'Queda 1 min');
      });

      test('formats remaining < 1 min when remaining < 60 seconds and not completed', () {
        // duration 2000, position 1950 -> 97.5% (< 98%), remaining 50s (< 60s)
        final itemLess1m = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 1950,
          durationInSeconds: 2000,
          updatedAt: testDate,
        );
        expect(itemLess1m.isCompleted, isFalse);
        expect(itemLess1m.remainingSeconds, 50);
        expect(itemLess1m.formattedRemaining, 'Queda < 1 min');
      });
    });

    group('formattedPosition and formattedDuration formatting', () {
      test('formats position in HH:MM:SS when hours > 0 and MM:SS when hours == 0', () {
        final itemLong = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 3665, // 01:01:05
          durationInSeconds: 7325, // 02:02:05
          updatedAt: testDate,
        );
        expect(itemLong.formattedPosition, '01:01:05');
        expect(itemLong.formattedDuration, '02:02:05');

        final itemShort = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 840, // 14:00
          durationInSeconds: 1500, // 25:00
          updatedAt: testDate,
        );
        expect(itemShort.formattedPosition, '14:00');
        expect(itemShort.formattedDuration, '25:00');

        final itemZero = ContinueWatchingItem(
          streamUrl: 'https://test.com/s.m3u8',
          title: 'Item',
          positionInSeconds: 0,
          durationInSeconds: 0,
          updatedAt: testDate,
        );
        expect(itemZero.formattedPosition, '00:00');
        expect(itemZero.formattedDuration, '00:00');
      });
    });

    group('copyWith, equality and serialization', () {
      test('copyWith produces updated clone without mutating original', () {
        final original = ContinueWatchingItem(
          streamUrl: 'https://test.com/ep1.m3u8',
          title: 'Breaking Bad',
          positionInSeconds: 400,
          durationInSeconds: 3000,
          updatedAt: testDate,
          posterUrl: 'https://test.com/poster.jpg',
          profileId: 'prof-123',
          mediaType: 'series',
          seasonNumber: 1,
          episodeNumber: 1,
          episodeTitle: 'Pilot',
        );

        final updated = original.copyWith(
          positionInSeconds: 500,
          episodeTitle: 'Pilot Extended',
        );

        expect(updated.positionInSeconds, 500);
        expect(updated.episodeTitle, 'Pilot Extended');
        expect(updated.streamUrl, original.streamUrl);
        expect(updated.title, original.title);
        expect(updated.durationInSeconds, original.durationInSeconds);
        expect(updated.updatedAt, original.updatedAt);
        expect(updated.posterUrl, original.posterUrl);
        expect(updated.profileId, original.profileId);
        expect(updated.mediaType, original.mediaType);
        expect(updated.seasonNumber, original.seasonNumber);
        expect(updated.episodeNumber, original.episodeNumber);

        // Original is completely unchanged (immutability)
        expect(original.positionInSeconds, 400);
        expect(original.episodeTitle, 'Pilot');
      });

      test('supports value equality (operator ==) and identical hashCode', () {
        final itemA = ContinueWatchingItem(
          streamUrl: 'https://test.com/movie.m3u8',
          title: 'Dune',
          positionInSeconds: 1200,
          durationInSeconds: 9000,
          updatedAt: testDate,
          profileId: 'profile-a',
        );

        final itemB = ContinueWatchingItem(
          streamUrl: 'https://test.com/movie.m3u8',
          title: 'Dune',
          positionInSeconds: 1200,
          durationInSeconds: 9000,
          updatedAt: testDate,
          profileId: 'profile-a',
        );

        final itemDifferent = itemA.copyWith(positionInSeconds: 1201);

        expect(itemA, equals(itemB));
        expect(itemA.hashCode, equals(itemB.hashCode));
        expect(itemA, isNot(equals(itemDifferent)));
      });

      test('serializes to JSON and deserializes correctly (roundtrip)', () {
        final original = ContinueWatchingItem(
          streamUrl: 'https://test.com/movie.m3u8',
          title: 'Oppenheimer',
          positionInSeconds: 5400,
          durationInSeconds: 10800,
          updatedAt: testDate,
          posterUrl: 'https://test.com/oppenheimer.png',
          profileId: 'profile-456',
          mediaType: 'movie',
          seasonNumber: null,
          episodeNumber: null,
          episodeTitle: null,
        );

        final jsonMap = original.toJson();
        expect(jsonMap['streamUrl'], 'https://test.com/movie.m3u8');
        expect(jsonMap['title'], 'Oppenheimer');
        expect(jsonMap['positionInSeconds'], 5400);
        expect(jsonMap['durationInSeconds'], 10800);
        expect(jsonMap['updatedAt'], testDate.toIso8601String());
        expect(jsonMap['posterUrl'], 'https://test.com/oppenheimer.png');
        expect(jsonMap['profileId'], 'profile-456');
        expect(jsonMap['mediaType'], 'movie');

        final reconstructed = ContinueWatchingItem.fromJson(jsonMap);
        expect(reconstructed, equals(original));
      });
    });
  });
}
