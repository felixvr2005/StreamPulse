import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/vod_episode_candidate.dart';
import 'package:iptv_stream_app/features/vod/domain/services/vod_episode_normalizer.dart';

void main() {
  late VodEpisodeNormalizer normalizer;

  setUp(() {
    normalizer = const VodEpisodeNormalizer();
  });

  group('VodEpisodeNormalizer - Season 0 Specials', () {
    test('identifies Season 0 as special episode and formats S00E01', () {
      final candidates = normalizer.generateCandidates(
        season: 0,
        episode: 1,
        rawTitle: 'The Christmas Special',
      );

      expect(candidates, isNotEmpty);
      final primary = candidates.first;
      expect(primary.season, 0);
      expect(primary.episode, 1);
      expect(primary.isSpecial, isTrue);
      expect(primary.formattedCode, 'S00E01');
    });

    test('parses specials with textual identifiers like "Special 3" or "OVA 2"', () {
      final parsed = normalizer.parseEpisodeString('Special 3');
      expect(parsed, isNotNull);
      expect(parsed!.season, 0);
      expect(parsed.episode, 3);
      expect(parsed.isSpecial, isTrue);

      final ova = normalizer.parseEpisodeString('OVA 2');
      expect(ova, isNotNull);
      expect(ova!.season, 0);
      expect(ova.episode, 2);
      expect(ova.isSpecial, isTrue);
    });

    test('generates alternate candidates for Season 0 with movie and standalone queries', () {
      final candidates = normalizer.generateCandidates(
        season: 0,
        episode: 2,
        rawTitle: 'Planet Earth Special: The Making Of',
      );

      final codes = candidates.map((c) => c.formattedCode).toList();
      expect(codes, contains('S00E02'));
      expect(candidates.any((c) => c.alternateQuery != null), isTrue);
    });
  });

  group('VodEpisodeNormalizer - Double Episodes (SxxExx-Exx / 1-2)', () {
    test('parses double episode formats correctly (S01E01-E02, S01E01-02, 1-2)', () {
      final result1 = normalizer.parseEpisodeString('S01E01-E02');
      expect(result1, isNotNull);
      expect(result1!.season, 1);
      expect(result1.episode, 1);
      expect(result1.secondaryEpisode, 2);
      expect(result1.isDoubleEpisode, isTrue);

      final result2 = normalizer.parseEpisodeString('S02E05-06');
      expect(result2, isNotNull);
      expect(result2!.season, 2);
      expect(result2.episode, 5);
      expect(result2.secondaryEpisode, 6);
      expect(result2.isDoubleEpisode, isTrue);

      final result3 = normalizer.parseEpisodeString('1-2');
      expect(result3, isNotNull);
      expect(result3!.season, 1);
      expect(result3.episode, 1);
      expect(result3.secondaryEpisode, 2);
      expect(result3.isDoubleEpisode, isTrue);
    });

    test('matches requested episode within a double episode range', () {
      final candidate = const VodEpisodeCandidate(
        season: 1,
        episode: 1,
        secondaryEpisode: 2,
        isDoubleEpisode: true,
      );

      expect(normalizer.matchesEpisode(candidate, requestedSeason: 1, requestedEpisode: 1), isTrue);
      expect(normalizer.matchesEpisode(candidate, requestedSeason: 1, requestedEpisode: 2), isTrue);
      expect(normalizer.matchesEpisode(candidate, requestedSeason: 1, requestedEpisode: 3), isFalse);
      expect(normalizer.matchesEpisode(candidate, requestedSeason: 2, requestedEpisode: 1), isFalse);
    });

    test('generates candidate queries including individual and joined numbers', () {
      final candidates = normalizer.generateCandidates(
        season: 1,
        episode: 2,
        rawTitle: 'Part 1 & Part 2',
      );

      final codes = candidates.map((c) => c.formattedCode).toList();
      expect(codes, contains('S01E02'));
      // Candidate should also consider potential double-episode prefix
      expect(candidates.any((c) => c.secondaryEpisode != null || c.alternateQuery != null), isTrue);
    });

    test('generates forward double episode candidate for episode 1 premiere (S01E01-E02)', () {
      final candidates = normalizer.generateCandidates(season: 1, episode: 1);
      final doublePremiere = candidates.firstWhere(
        (c) => c.isDoubleEpisode && c.episode == 1 && c.secondaryEpisode == 2,
      );
      expect(doublePremiere.alternateQuery, 'S01E01-E02');
    });
  });

  group('VodEpisodeNormalizer - TMDB vs VOD Numbering Discrepancies', () {
    test('generates absolute numbering candidates for Anime or long-running series', () {
      final candidates = normalizer.generateCandidates(
        season: 2,
        episode: 5,
        absoluteEpisodeNumber: 29,
        rawTitle: 'Jujutsu Kaisen Episode 29',
      );

      expect(candidates.length, greaterThanOrEqualTo(2));
      final hasStandard = candidates.any((c) => c.season == 2 && c.episode == 5);
      final hasAbsolute = candidates.any((c) => c.episode == 29);
      expect(hasStandard, isTrue);
      expect(hasAbsolute, isTrue);
    });

    test('handles standard SxxExx and 1x01 string parsing', () {
      final standard = normalizer.parseEpisodeString('S03E14');
      expect(standard, isNotNull);
      expect(standard!.season, 3);
      expect(standard.episode, 14);
      expect(standard.isDoubleEpisode, isFalse);

      final legacy = normalizer.parseEpisodeString('3x14');
      expect(legacy, isNotNull);
      expect(legacy!.season, 3);
      expect(legacy.episode, 14);
    });

    test('returns null gracefully on empty, invalid, or unparseable input', () {
      expect(normalizer.parseEpisodeString(''), isNull);
      expect(normalizer.parseEpisodeString('   '), isNull);
      expect(normalizer.parseEpisodeString('NonExistentEpisodeString'), isNull);
      expect(normalizer.parseEpisodeString('Season Finale'), isNull);
    });

    test('normalizes negative or invalid bounds to safe defaults', () {
      final candidates = normalizer.generateCandidates(season: -1, episode: -5);
      expect(candidates, isNotEmpty);
      expect(candidates.first.season, 1);
      expect(candidates.first.episode, 1);
    });
  });
}
