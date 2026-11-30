import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_source.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/stream_quality.dart';
import 'package:iptv_stream_app/features/iptv/domain/services/channel_deduplicator_service.dart';

void main() {
  late ChannelDeduplicatorService deduplicator;

  setUp(() {
    deduplicator = const ChannelDeduplicatorService();
  });

  group('ChannelDeduplicatorService - Country/Region Prefix Cleaning', () {
    test('cleans ES | prefix with various spacing and casing', () {
      expect(deduplicator.cleanCountryPrefix('ES | La 1'), 'La 1');
      expect(deduplicator.cleanCountryPrefix('ES|La 1'), 'La 1');
      expect(deduplicator.cleanCountryPrefix('es | Antena 3'), 'Antena 3');
      expect(deduplicator.cleanCountryPrefix('ES  |   Cuatro'), 'Cuatro');
    });

    test('cleans ES: prefix', () {
      expect(deduplicator.cleanCountryPrefix('ES: Telecinco'), 'Telecinco');
      expect(deduplicator.cleanCountryPrefix('es: laSexta'), 'laSexta');
      expect(deduplicator.cleanCountryPrefix('ES:Telecinco'), 'Telecinco');
    });

    test('cleans [ES] bracketed prefix', () {
      expect(deduplicator.cleanCountryPrefix('[ES] Movistar LaLiga'), 'Movistar LaLiga');
      expect(deduplicator.cleanCountryPrefix('[es] DAZN F1'), 'DAZN F1');
      expect(deduplicator.cleanCountryPrefix('[ES]Teledeporte'), 'Teledeporte');
    });

    test('cleans ESP - hyphenated prefix', () {
      expect(deduplicator.cleanCountryPrefix('ESP - Teledeporte'), 'Teledeporte');
      expect(deduplicator.cleanCountryPrefix('esp - Clan'), 'Clan');
      expect(deduplicator.cleanCountryPrefix('ESP-24 Horas'), '24 Horas');
    });

    test('cleans SPAIN | and other regional prefixes', () {
      expect(deduplicator.cleanCountryPrefix('SPAIN | Movistar Plus+'), 'Movistar Plus+');
      expect(deduplicator.cleanCountryPrefix('spain | Eurosport 1'), 'Eurosport 1');
      expect(deduplicator.cleanCountryPrefix('SPAIN: Real Madrid TV'), 'Real Madrid TV');
      expect(deduplicator.cleanCountryPrefix('[ESP] Gol Play'), 'Gol Play');
    });

    test('leaves channel names without country prefixes untouched', () {
      expect(deduplicator.cleanCountryPrefix('La 1'), 'La 1');
      expect(deduplicator.cleanCountryPrefix('Eurosport 2'), 'Eurosport 2');
      expect(deduplicator.cleanCountryPrefix(''), '');
      expect(deduplicator.cleanCountryPrefix('   '), '');
    });
  });

  group('ChannelDeduplicatorService - Quality & Noise Tag Cleaning', () {
    test('cleans bracketed and parenthesized quality tags ([FHD], (4K), [HD], [SD])', () {
      expect(deduplicator.cleanTagsAndQuality('La 1 [FHD]'), 'La 1');
      expect(deduplicator.cleanTagsAndQuality('Antena 3 (4K)'), 'Antena 3');
      expect(deduplicator.cleanTagsAndQuality('Telecinco [HD]'), 'Telecinco');
      expect(deduplicator.cleanTagsAndQuality('Cuatro (SD)'), 'Cuatro');
      expect(deduplicator.cleanTagsAndQuality('DAZN 1 [1080p]'), 'DAZN 1');
    });

    test('cleans operational and service tags (RAW, VIP, PREMIUM, BACKUP)', () {
      expect(deduplicator.cleanTagsAndQuality('Movistar LaLiga RAW'), 'Movistar LaLiga');
      expect(deduplicator.cleanTagsAndQuality('Movistar Liga de Campeones VIP'), 'Movistar Liga de Campeones');
      expect(deduplicator.cleanTagsAndQuality('DAZN F1 PREMIUM'), 'DAZN F1');
      expect(deduplicator.cleanTagsAndQuality('Eurosport 1 BACKUP'), 'Eurosport 1');
      expect(deduplicator.cleanTagsAndQuality('La 1 [BACKUP]'), 'La 1');
    });

    test('cleans specific broadcaster tags like (TVE Directo)', () {
      expect(deduplicator.cleanTagsAndQuality('La 1 (TVE Directo)'), 'La 1');
      expect(deduplicator.cleanTagsAndQuality('La 2 [TVE Directo]'), 'La 2');
      expect(deduplicator.cleanTagsAndQuality('Teledeporte Directo'), 'Teledeporte');
    });

    test('cleans stacked multiple tags in mixed order', () {
      const stacked = 'ES | Movistar LaLiga [FHD] RAW VIP (BACKUP)';
      final withoutPrefix = deduplicator.cleanCountryPrefix(stacked);
      final cleaned = deduplicator.cleanTagsAndQuality(withoutPrefix);
      expect(cleaned, 'Movistar LaLiga');
    });

    test('getCanonicalName executes full pipeline with normalized spacing', () {
      expect(deduplicator.getCanonicalName('  ES |   La 1   [FHD]  (TVE Directo)  '), 'La 1');
      expect(deduplicator.getCanonicalName('[ES] Antena 3 (4K) RAW VIP'), 'Antena 3');
      expect(deduplicator.getCanonicalName('ESP - Movistar LaLiga PREMIUM BACKUP'), 'Movistar LaLiga');
      expect(deduplicator.getCanonicalName('SPAIN | Eurosport 1 [HD]'), 'Eurosport 1');
    });
  });

  group('ChannelDeduplicatorService - StreamQuality Extraction', () {
    test('extracts StreamQuality.uhd4k from name and resolution markers', () {
      expect(deduplicator.extractQuality('DAZN 1 (4K)'), StreamQuality.uhd4k);
      expect(deduplicator.extractQuality('Movistar LaLiga 4K UHD'), StreamQuality.uhd4k);
      expect(deduplicator.extractQuality('Canal UHD'), StreamQuality.uhd4k);
      expect(deduplicator.extractQuality('Stream 2160p'), StreamQuality.uhd4k);
    });

    test('extracts StreamQuality.fhd from 1080p, FHD, and Full HD markers', () {
      expect(deduplicator.extractQuality('La 1 [FHD]'), StreamQuality.fhd);
      expect(deduplicator.extractQuality('Antena 3 1080p'), StreamQuality.fhd);
      expect(deduplicator.extractQuality('Cuatro Full HD'), StreamQuality.fhd);
      expect(deduplicator.extractQuality('Telecinco 1080i'), StreamQuality.fhd);
    });

    test('extracts StreamQuality.hd from HD and 720p markers', () {
      expect(deduplicator.extractQuality('Teledeporte HD'), StreamQuality.hd);
      expect(deduplicator.extractQuality('Clan [720p]'), StreamQuality.hd);
      expect(deduplicator.extractQuality('laSexta (HD)'), StreamQuality.hd);
    });

    test('extracts StreamQuality.sd from SD, 576p, and 480p markers', () {
      expect(deduplicator.extractQuality('Canal 24H SD'), StreamQuality.sd);
      expect(deduplicator.extractQuality('Trece [576p]'), StreamQuality.sd);
      expect(deduplicator.extractQuality('Paramount Network 480p'), StreamQuality.sd);
    });

    test('falls back to URL inspection when name has no quality indicator', () {
      expect(
        deduplicator.extractQuality('La 1', url: 'https://cdn.example.com/live/la1_1080p.m3u8'),
        StreamQuality.fhd,
      );
      expect(
        deduplicator.extractQuality('La 1', url: 'https://cdn.example.com/live/la1_4k.m3u8'),
        StreamQuality.uhd4k,
      );
      expect(
        deduplicator.extractQuality('La 1', url: 'https://cdn.example.com/live/la1_720p/chunk.m3u8'),
        StreamQuality.hd,
      );
    });

    test('returns StreamQuality.unknown when neither name nor URL indicate quality', () {
      expect(deduplicator.extractQuality('La 1 General'), StreamQuality.unknown);
      expect(deduplicator.extractQuality(''), StreamQuality.unknown);
      expect(
        deduplicator.extractQuality('Canal X', url: 'https://stream.com/live.m3u8'),
        StreamQuality.unknown,
      );
    });
  });

  group('ChannelDeduplicatorService - Deduplication and Merging', () {
    test('merges multiple channels with identical canonical name into 1 ChannelEntity', () {
      const ch1 = ChannelEntity(
        id: 'es_la1_fhd',
        name: 'ES | La 1 [FHD]',
        urlStream: 'https://stream.com/la1_fhd.m3u8',
        category: 'General',
        urlLogo: 'https://img.com/la1.png',
        epgId: 'la1.es',
      );
      const ch2 = ChannelEntity(
        id: 'es_la1_hd',
        name: 'ESP - La 1 HD (TVE Directo)',
        urlStream: 'https://stream.com/la1_hd.m3u8',
        category: 'General',
      );
      const ch3 = ChannelEntity(
        id: 'es_la1_4k',
        name: '[ES] La 1 (4K) RAW',
        urlStream: 'https://stream.com/la1_4k.m3u8',
        category: 'General',
      );

      final mergedList = deduplicator.deduplicateAndMerge([ch1, ch2, ch3]);

      expect(mergedList.length, 1);
      final merged = mergedList.first;
      expect(merged.name, 'La 1');
      expect(merged.urlLogo, 'https://img.com/la1.png');
      expect(merged.epgId, 'la1.es');
      expect(merged.category, 'General');
      expect(merged.sources.length, 3);
      expect(merged.sources.first, isA<ChannelSource>());
    });

    test('sorts merged sources by quality descending (UHD4K > FHD > HD > SD > unknown)', () {
      const chSd = ChannelEntity(
        id: 'sd_1',
        name: 'Teledeporte SD',
        urlStream: 'https://stream.com/tdp_sd.m3u8',
      );
      const ch4k = ChannelEntity(
        id: 'uhd_1',
        name: 'Teledeporte 4K',
        urlStream: 'https://stream.com/tdp_4k.m3u8',
      );
      const chFhd = ChannelEntity(
        id: 'fhd_1',
        name: 'Teledeporte [FHD]',
        urlStream: 'https://stream.com/tdp_fhd.m3u8',
      );
      const chHd = ChannelEntity(
        id: 'hd_1',
        name: 'Teledeporte HD',
        urlStream: 'https://stream.com/tdp_hd.m3u8',
      );

      final result = deduplicator.deduplicateAndMerge([chSd, ch4k, chFhd, chHd]);

      expect(result.length, 1);
      final sources = result.first.sources;
      expect(sources.map((s) => s.quality).toList(), [
        StreamQuality.uhd4k,
        StreamQuality.fhd,
        StreamQuality.hd,
        StreamQuality.sd,
      ]);
      // The primary urlStream points to the highest quality source
      expect(result.first.urlStream, 'https://stream.com/tdp_4k.m3u8');
    });

    test('filters out duplicate stream URLs during merge', () {
      const chA = ChannelEntity(
        id: 'a',
        name: 'ES | Antena 3 HD',
        urlStream: 'https://stream.com/antena3.m3u8',
      );
      const chB = ChannelEntity(
        id: 'b',
        name: '[ES] Antena 3 [HD] BACKUP',
        urlStream: 'https://stream.com/antena3.m3u8', // duplicate URL
      );
      const chC = ChannelEntity(
        id: 'c',
        name: 'Antena 3 4K',
        urlStream: 'https://stream.com/antena3_4k.m3u8',
      );

      final result = deduplicator.deduplicateAndMerge([chA, chB, chC]);

      expect(result.length, 1);
      expect(result.first.sources.length, 2);
      expect(result.first.sources.map((s) => s.url).toSet().length, 2);
    });

    test('preserves distinct channels with different canonical names', () {
      const ch1 = ChannelEntity(
        id: '1',
        name: 'ES | La 1 HD',
        urlStream: 'https://stream.com/la1.m3u8',
      );
      const ch2 = ChannelEntity(
        id: '2',
        name: 'ES | La 2 HD',
        urlStream: 'https://stream.com/la2.m3u8',
      );
      const ch3 = ChannelEntity(
        id: '3',
        name: 'ES | Antena 3 HD',
        urlStream: 'https://stream.com/a3.m3u8',
      );

      final result = deduplicator.deduplicateAndMerge([ch1, ch2, ch3]);

      expect(result.length, 3);
      expect(result.map((c) => c.name).toList(), ['La 1', 'La 2', 'Antena 3']);
      for (final ch in result) {
        expect(ch.sources.length, 1);
      }
    });

    test('handles empty channel list safely', () {
      final result = deduplicator.deduplicateAndMerge([]);
      expect(result, isEmpty);
    });

    test('handles 1000+ items performantly without stack overflow or data corruption', () {
      final largeList = List.generate(
        1000,
        (i) => ChannelEntity(
          id: 'ch_$i',
          name: 'ES | Canal ${i % 50} [${i % 2 == 0 ? "FHD" : "HD"}]',
          urlStream: 'https://cdn.example.com/live/ch_${i % 50}_$i.m3u8',
        ),
      );

      final stopwatch = Stopwatch()..start();
      final result = deduplicator.deduplicateAndMerge(largeList);
      stopwatch.stop();

      expect(result.length, 50);
      expect(stopwatch.elapsedMilliseconds, lessThan(2000));
    });
  });
}
