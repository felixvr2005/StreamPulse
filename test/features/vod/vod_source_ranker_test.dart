import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/player/domain/entities/media_language_preferences.dart';
import 'package:iptv_stream_app/features/player/domain/entities/stream_source.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/ranked_vod_source.dart';
import 'package:iptv_stream_app/features/vod/domain/services/vod_source_ranker.dart';

void main() {
  late VodSourceRanker ranker;
  late MediaLanguagePreferences spanishPrefs;

  setUp(() {
    ranker = const VodSourceRanker();
    spanishPrefs = const MediaLanguagePreferences(
      preferredAudioLanguages: ['es', 'spa', 'castellano', 'lat'],
    );
  });

  group('VodSourceRanker - Resolution Priority (4K > 1080p > 720p)', () {
    test('ranks 4K UHD higher than 1080p and 720p', () {
      final source720 = const StreamSource(
        label: 'AutoEmbed [720p HD]',
        url: 'https://cdn.example.com/movie_720.m3u8',
      );
      final source4k = const StreamSource(
        label: 'VidLink Pro [4K UHD 2160p]',
        url: 'https://cdn.example.com/movie_4k.m3u8',
      );
      final source1080 = const StreamSource(
        label: 'Torrentio [1080p FHD]',
        url: 'https://cdn.example.com/movie_1080.m3u8',
      );

      final ranked = ranker.rankSources(
        sources: [
          RankedCandidate(source: source720, ttfbMs: 100),
          RankedCandidate(source: source4k, ttfbMs: 100),
          RankedCandidate(source: source1080, ttfbMs: 100),
        ],
        preferences: spanishPrefs,
      );

      expect(ranked.length, 3);
      expect(ranked[0].source.url, source4k.url);
      expect(ranked[1].source.url, source1080.url);
      expect(ranked[2].source.url, source720.url);
    });
  });

  group('VodSourceRanker - iOS Native Codecs (H.264 / HEVC)', () {
    test('prioritizes iOS native hardware codecs (HEVC/H.264) over non-native (AV1)', () {
      final av1Source = const StreamSource(
        label: 'Torrentio 1080p [AV1]',
        url: 'https://cdn.example.com/movie_1080_av1.mp4',
      );
      final hevcSource = const StreamSource(
        label: 'Torrentio 1080p [HEVC x265]',
        url: 'https://cdn.example.com/movie_1080_hevc.mp4',
      );
      final h264Source = const StreamSource(
        label: 'VidLink 1080p [H.264 AVC]',
        url: 'https://cdn.example.com/movie_1080_h264.mp4',
      );

      final ranked = ranker.rankSources(
        sources: [
          RankedCandidate(source: av1Source, ttfbMs: 100),
          RankedCandidate(source: hevcSource, ttfbMs: 100),
          RankedCandidate(source: h264Source, ttfbMs: 100),
        ],
        preferences: spanishPrefs,
      );

      // Both HEVC and H.264 are iOS native; AV1 is not native hardware decoded on typical iOS
      expect(ranked.last.source.url, av1Source.url);
      expect(
        ranked.take(2).map((r) => r.source.url).toList(),
        containsAll([hevcSource.url, h264Source.url]),
      );
    });
  });

  group('VodSourceRanker - MediaLanguagePreferences Matching', () {
    test('boosts streams matching preferred audio language over non-matching streams', () {
      final spanish1080 = const StreamSource(
        label: 'VidLink 1080p [Castellano / Spanish]',
        url: 'https://cdn.example.com/movie_es_1080.m3u8',
      );
      final russian1080 = const StreamSource(
        label: 'SuperEmbed 1080p [Russian / Dub]',
        url: 'https://cdn.example.com/movie_ru_1080.m3u8',
      );

      final ranked = ranker.rankSources(
        sources: [
          RankedCandidate(source: russian1080, ttfbMs: 100),
          RankedCandidate(source: spanish1080, ttfbMs: 100),
        ],
        preferences: spanishPrefs,
      );

      expect(ranked.first.source.url, spanish1080.url);
      expect(ranked.first.matchesPreferredLanguage, isTrue);
      expect(ranked.last.matchesPreferredLanguage, isFalse);
    });

    test('does NOT false-positive match language "es" on words like "series" or "movies"', () {
      final russianSeries = const StreamSource(
        label: 'SuperEmbed 1080p [Russian Dub]',
        url: 'https://cdn.example.com/series/s01e01_movies.m3u8',
      );

      final ranked = ranker.rankSources(
        sources: [RankedCandidate(source: russianSeries, ttfbMs: 100)],
        preferences: spanishPrefs,
      );

      expect(ranked.first.matchesPreferredLanguage, isFalse);
    });
  });

  group('VodSourceRanker - Strict Spanish Language Tiers (Castellano vs Latino vs VOSE)', () {
    test('awards +1500 points to Castellano sources when Spanish is preferred', () {
      // 1080p (3000) + H.264 (500) + Castellano (1500) = 5000
      final castellanoSource = const StreamSource(
        label: 'Torrentio 1080p [Castellano / es-ES] H.264',
        url: 'https://cdn.example.com/movie_castellano.m3u8',
      );

      final ranked = ranker.rankSources(
        sources: [RankedCandidate(source: castellanoSource, ttfbMs: 100)],
        preferences: spanishPrefs,
      );

      expect(ranked.first.score, 5000);
      expect(ranked.first.matchesPreferredLanguage, isTrue);
    });

    test('penalizes Latino sources (-800 points) when Spanish (Spain) is preferred', () {
      // 1080p (3000) + H.264 (500) - Latino (800) = 2700
      final latinoSource = const StreamSource(
        label: 'Torrentio 1080p [Latino / es-419] H.264',
        url: 'https://cdn.example.com/movie_latino.m3u8',
      );

      final ranked = ranker.rankSources(
        sources: [RankedCandidate(source: latinoSource, ttfbMs: 100)],
        preferences: spanishPrefs,
      );

      expect(ranked.first.score, 2700);
      expect(ranked.first.matchesPreferredLanguage, isFalse);
    });

    test('awards +600 points to VOSE / Spanish subtitle sources', () {
      // 1080p (3000) + H.264 (500) + VOSE (600) = 4100
      final voseSource = const StreamSource(
        label: 'VidLink 1080p [VOSE / Spanish Subtitles] H.264',
        url: 'https://cdn.example.com/movie_vose.m3u8',
      );

      final ranked = ranker.rankSources(
        sources: [RankedCandidate(source: voseSource, ttfbMs: 100)],
        preferences: spanishPrefs,
      );

      expect(ranked.first.score, 4100);
      expect(ranked.first.matchesPreferredLanguage, isTrue);
    });

    test('awards +1000 points to other matched language when user has non-Spanish preference', () {
      // 1080p (3000) + H.264 (500) + English matched (1000) = 4500
      const englishPrefs = MediaLanguagePreferences(
        preferredAudioLanguages: ['en', 'eng', 'english'],
      );
      final englishSource = const StreamSource(
        label: 'VidLink 1080p [English Audio] H.264',
        url: 'https://cdn.example.com/movie_english.m3u8',
      );

      final ranked = ranker.rankSources(
        sources: [RankedCandidate(source: englishSource, ttfbMs: 100)],
        preferences: englishPrefs,
      );

      expect(ranked.first.score, 4500);
      expect(ranked.first.matchesPreferredLanguage, isTrue);
    });

    test('awards +0 points when source language does not match preferences', () {
      // 1080p (3000) + H.264 (500) + None (0) = 3500
      final russianSource = const StreamSource(
        label: 'VidLink 1080p [Russian Dub] H.264',
        url: 'https://cdn.example.com/movie_russian.m3u8',
      );

      final ranked = ranker.rankSources(
        sources: [RankedCandidate(source: russianSource, ttfbMs: 100)],
        preferences: spanishPrefs,
      );

      expect(ranked.first.score, 3500);
      expect(ranked.first.matchesPreferredLanguage, isFalse);
    });

    test('strictly enforces hierarchy: Castellano > VOSE > Foreign > Latino', () {
      final foreignSource = const StreamSource(
        label: 'Stream 1080p [German Audio] H.264',
        url: 'https://cdn.example.com/german.m3u8',
      );
      final voseSource = const StreamSource(
        label: 'Stream 1080p [VOSE] H.264',
        url: 'https://cdn.example.com/vose.m3u8',
      );
      final latinoSource = const StreamSource(
        label: 'Stream 1080p [Latino] H.264',
        url: 'https://cdn.example.com/latino.m3u8',
      );
      final castellanoSource = const StreamSource(
        label: 'Stream 1080p [Castellano] H.264',
        url: 'https://cdn.example.com/castellano.m3u8',
      );

      final ranked = ranker.rankSources(
        sources: [
          RankedCandidate(source: foreignSource, ttfbMs: 100),
          RankedCandidate(source: voseSource, ttfbMs: 100),
          RankedCandidate(source: latinoSource, ttfbMs: 100),
          RankedCandidate(source: castellanoSource, ttfbMs: 100),
        ],
        preferences: spanishPrefs,
      );

      expect(ranked[0].source.url, castellanoSource.url);
      expect(ranked[0].score, 5000);
      expect(ranked[1].source.url, voseSource.url);
      expect(ranked[1].score, 4100);
      expect(ranked[2].source.url, foreignSource.url);
      expect(ranked[2].score, 3500);
      expect(ranked[3].source.url, latinoSource.url);
      expect(ranked[3].score, 2700);
    });

    test('resolves ties within the same language tier using ttfbMs', () {
      final slowCastellano = const StreamSource(
        label: 'Server A 1080p [Castellano] H.264',
        url: 'https://slow.cdn.com/stream.m3u8',
      );
      final fastCastellano = const StreamSource(
        label: 'Server B 1080p [Castellano] H.264',
        url: 'https://fast.cdn.com/stream.m3u8',
      );

      final ranked = ranker.rankSources(
        sources: [
          RankedCandidate(source: slowCastellano, ttfbMs: 450),
          RankedCandidate(source: fastCastellano, ttfbMs: 38),
        ],
        preferences: spanishPrefs,
      );

      expect(ranked.first.source.url, fastCastellano.url);
      expect(ranked.first.ttfbMs, 38);
      expect(ranked.last.source.url, slowCastellano.url);
      expect(ranked.first.score, ranked.last.score);
    });

    test('detects language from candidate.language metadata attribute', () {
      const neutralSource = StreamSource(
        label: 'Neutral Stream 1080p H.264',
        url: 'https://cdn.example.com/video.mp4',
      );

      const castellanoByCode = RankedCandidate(
        source: neutralSource,
        ttfbMs: 100,
        language: 'es-ES',
      );
      const latinoByCode = RankedCandidate(
        source: neutralSource,
        ttfbMs: 100,
        language: 'es-419',
      );
      const voseByCode = RankedCandidate(
        source: neutralSource,
        ttfbMs: 100,
        language: 'vose',
      );

      final rankedCastellano = ranker.rankSources(
        sources: [castellanoByCode],
        preferences: spanishPrefs,
      );
      final rankedLatino = ranker.rankSources(
        sources: [latinoByCode],
        preferences: spanishPrefs,
      );
      final rankedVose = ranker.rankSources(
        sources: [voseByCode],
        preferences: spanishPrefs,
      );

      expect(rankedCastellano.first.score, 5000);
      expect(rankedLatino.first.score, 2700);
      expect(rankedVose.first.score, 4100);
    });

    test('Castellano audio takes priority when both Castellano and VOSE are mentioned', () {
      final dualSource = const StreamSource(
        label: 'Movie 1080p [Castellano Dual VOSE] H.264',
        url: 'https://cdn.example.com/movie_dual.m3u8',
      );

      final ranked = ranker.rankSources(
        sources: [RankedCandidate(source: dualSource, ttfbMs: 100)],
        preferences: spanishPrefs,
      );

      // Should be awarded Castellano bonus (+1500), not just VOSE (+400)
      expect(ranked.first.score, 5000);
    });
  });

  group('VodSourceRanker - TTFB Latency Tie-Breaker', () {
    test('uses lower TTFB latency as tie-breaker when resolution and codecs match', () {
      final fastServer = const StreamSource(
        label: 'AutoEmbed Fast 1080p H.264',
        url: 'https://fast.cdn.com/stream.m3u8',
      );
      final slowServer = const StreamSource(
        label: 'AutoEmbed Multi 1080p H.264',
        url: 'https://slow.cdn.com/stream.m3u8',
      );

      final ranked = ranker.rankSources(
        sources: [
          RankedCandidate(source: slowServer, ttfbMs: 850),
          RankedCandidate(source: fastServer, ttfbMs: 65),
        ],
        preferences: spanishPrefs,
      );

      expect(ranked.first.source.url, fastServer.url);
      expect(ranked.first.ttfbMs, 65);
      expect(ranked.last.source.url, slowServer.url);
    });
  });

  group('VodSourceRanker - Edge Cases', () {
    test('handles empty input list safely', () {
      final ranked = ranker.rankSources(
        sources: [],
        preferences: spanishPrefs,
      );
      expect(ranked, isEmpty);
    });

    test('handles missing or default preferences safely', () {
      final source = const StreamSource(
        label: 'Standard Stream',
        url: 'https://cdn.example.com/video.mp4',
      );
      final ranked = ranker.rankSources(
        sources: [RankedCandidate(source: source, ttfbMs: 200)],
        preferences: null,
      );
      expect(ranked, hasLength(1));
    });

    test('RankedCandidate and RankedVodSource support equality, hashCode and copyWith', () {
      const source = StreamSource(label: 's1', url: 'https://cdn.com/1');
      const candidate1 = RankedCandidate(source: source, ttfbMs: 100);
      const candidate2 = RankedCandidate(source: source, ttfbMs: 100);
      expect(candidate1, equals(candidate2));
      expect(candidate1.hashCode, equals(candidate2.hashCode));

      final ranked = ranker.rankSources(sources: [candidate1]).first;
      final updated = ranked.copyWith(score: 5000);
      expect(updated.score, 5000);
      expect(ranked == updated, isFalse);
      expect(ranked.hashCode, isNotNull);
    });
  });
}
