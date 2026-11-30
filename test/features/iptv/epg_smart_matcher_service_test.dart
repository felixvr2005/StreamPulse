import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/epg_programme_entity.dart';
import 'package:iptv_stream_app/features/iptv/domain/services/epg_smart_matcher_service.dart';

void main() {
  late EpgSmartMatcherService matcherService;
  final testNow = DateTime.utc(2026, 11, 22, 20, 30, 0);

  setUp(() {
    matcherService = const EpgSmartMatcherService();
  });

  group('EpgSmartMatcherService - Exact epgId Matching (Case-Insensitive)', () {
    final prog1 = EpgProgrammeEntity(
      channelId: 'la1.es',
      title: 'Telediario 2',
      start: DateTime.utc(2026, 11, 22, 20, 0, 0),
      stop: DateTime.utc(2026, 11, 22, 21, 0, 0),
    );
    final prog2 = EpgProgrammeEntity(
      channelId: 'la1.es',
      title: 'Película de la noche',
      start: DateTime.utc(2026, 11, 22, 21, 0, 0),
      stop: DateTime.utc(2026, 11, 22, 23, 0, 0),
    );

    test('matches exact epgId with identical casing', () {
      const channel = ChannelEntity(
        id: 'ch1',
        name: 'La 1',
        urlStream: 'https://stream.com/la1.m3u8',
        epgId: 'la1.es',
      );
      final epgData = {'la1.es': [prog1, prog2]};

      final matched = matcherService.matchChannel(
        channel: channel,
        epgByChannelId: epgData,
        currentTime: testNow,
      );

      expect(matched.currentProgramme?.title, 'Telediario 2');
      expect(matched.nextProgramme?.title, 'Película de la noche');
    });

    test('matches epgId case-insensitively (UPPERCASE vs lowercase)', () {
      const channel = ChannelEntity(
        id: 'ch1',
        name: 'La 1',
        urlStream: 'https://stream.com/la1.m3u8',
        epgId: 'LA1.ES',
      );
      final epgData = {'la1.es': [prog1, prog2]};

      final matched = matcherService.matchChannel(
        channel: channel,
        epgByChannelId: epgData,
        currentTime: testNow,
      );

      expect(matched.currentProgramme?.title, 'Telediario 2');
      expect(matched.nextProgramme?.title, 'Película de la noche');
    });

    test('resolves epgId from available EPG dictionary keys ignoring case', () {
      final resolved = matcherService.resolveEpgId(
        channelName: 'Telecinco HD',
        channelEpgId: 'TELECINCO.ES',
        availableEpgIds: ['la1.es', 'telecinco.es', 'antena3.es'],
      );

      expect(resolved, 'telecinco.es');
    });
  });

  group('EpgSmartMatcherService - Canonical Alias Catalogue Matching', () {
    test('matches TVE 1 <-> La 1 and La 1 HD aliases bidirectionally', () {
      expect(matcherService.isCanonicalAliasMatch('TVE 1', 'La 1'), isTrue);
      expect(matcherService.isCanonicalAliasMatch('La 1', 'TVE 1'), isTrue);
      expect(matcherService.isCanonicalAliasMatch('TVE 1 HD', 'La 1'), isTrue);
      expect(matcherService.isCanonicalAliasMatch('TVE1', 'La 1'), isTrue);
    });

    test('matches TDP <-> Teledeporte', () {
      expect(matcherService.isCanonicalAliasMatch('TDP', 'Teledeporte'), isTrue);
      expect(matcherService.isCanonicalAliasMatch('TDP HD', 'Teledeporte'), isTrue);
      expect(matcherService.isCanonicalAliasMatch('Teledeporte', 'TDP'), isTrue);
    });

    test('matches A3 <-> Antena 3', () {
      expect(matcherService.isCanonicalAliasMatch('A3', 'Antena 3'), isTrue);
      expect(matcherService.isCanonicalAliasMatch('Antena 3 HD', 'A3'), isTrue);
      expect(matcherService.isCanonicalAliasMatch('Antena3', 'Antena 3'), isTrue);
    });

    test('matches M+ LaLiga <-> Movistar LaLiga and sports variations', () {
      expect(matcherService.isCanonicalAliasMatch('M+ LaLiga', 'Movistar LaLiga'), isTrue);
      expect(matcherService.isCanonicalAliasMatch('Movistar LaLiga', 'M+ LaLiga'), isTrue);
      expect(matcherService.isCanonicalAliasMatch('M+ Liga de Campeones', 'Movistar Liga de Campeones'), isTrue);
      expect(matcherService.isCanonicalAliasMatch('M+ Deportes', 'Movistar Deportes'), isTrue);
    });

    test('matches general network aliases (T5 <-> Telecinco, La Sexta <-> laSexta)', () {
      expect(matcherService.isCanonicalAliasMatch('T5', 'Telecinco'), isTrue);
      expect(matcherService.isCanonicalAliasMatch('Telecinco HD', 'T5'), isTrue);
      expect(matcherService.isCanonicalAliasMatch('La Sexta', 'laSexta'), isTrue);
      expect(matcherService.isCanonicalAliasMatch('lasexta hd', 'La Sexta'), isTrue);
    });

    test('links channel without epgId to EPG via canonical alias catalogue', () {
      const channel = ChannelEntity(
        id: 'ch_tdp',
        name: 'TDP HD',
        urlStream: 'https://stream.com/tdp.m3u8',
      );
      final tdpProgrammes = [
        EpgProgrammeEntity(
          channelId: 'teledeporte.es',
          title: 'Directo Balonmano Liga ASOBAL',
          start: DateTime.utc(2026, 11, 22, 20, 0, 0),
          stop: DateTime.utc(2026, 11, 22, 21, 30, 0),
        ),
        EpgProgrammeEntity(
          channelId: 'teledeporte.es',
          title: 'Estudio Estadio',
          start: DateTime.utc(2026, 11, 22, 21, 30, 0),
          stop: DateTime.utc(2026, 11, 22, 23, 0, 0),
        ),
      ];
      final epgData = {'teledeporte.es': tdpProgrammes};

      final matched = matcherService.matchChannel(
        channel: channel,
        epgByChannelId: epgData,
        currentTime: testNow,
      );

      expect(matched.currentProgramme?.title, 'Directo Balonmano Liga ASOBAL');
      expect(matched.nextProgramme?.title, 'Estudio Estadio');
    });
  });

  group('EpgSmartMatcherService - Fuzzy Matching for Noisy Variations', () {
    test('matches noisy broadcaster title with tags to clean EPG entry', () {
      final progNow = EpgProgrammeEntity(
        channelId: 'movistar_laliga.es',
        title: 'El Post de LaLiga',
        start: DateTime.utc(2026, 11, 22, 20, 0, 0),
        stop: DateTime.utc(2026, 11, 22, 22, 0, 0),
      );
      final epgData = {
        'movistar_laliga.es': [progNow],
      };

      const noisyChannel = ChannelEntity(
        id: 'noisy_1',
        name: '  [ES] Movistar  La Liga  HD (Backup) ',
        urlStream: 'https://stream.com/m_laliga.m3u8',
      );

      final matched = matcherService.matchChannel(
        channel: noisyChannel,
        epgByChannelId: epgData,
        currentTime: testNow,
      );

      expect(matched.currentProgramme?.title, 'El Post de LaLiga');
    });

    test('calculates high similarity for noisy variations of Antena 3', () {
      final similarity = matcherService.calculateFuzzySimilarity(
        'Antena 3 HD Directo',
        'Antena 3',
      );
      expect(similarity, greaterThanOrEqualTo(0.75));
    });

    test('calculates low similarity for completely unrelated channels', () {
      final similarity = matcherService.calculateFuzzySimilarity(
        'La 1',
        'Teledeporte',
      );
      expect(similarity, lessThan(0.3));
    });

    test('does not mistakenly match unrelated channels even with partial token overlaps', () {
      final progLa1 = EpgProgrammeEntity(
        channelId: 'la1.es',
        title: 'La 1 Noticias',
        start: DateTime.utc(2026, 11, 22, 20, 0, 0),
        stop: DateTime.utc(2026, 11, 22, 21, 0, 0),
      );
      final epgData = {'la1.es': [progLa1]};

      const la2Channel = ChannelEntity(
        id: 'la2',
        name: 'La 2 HD',
        urlStream: 'https://stream.com/la2.m3u8',
      );

      final matched = matcherService.matchChannel(
        channel: la2Channel,
        epgByChannelId: epgData,
        currentTime: testNow,
      );

      // Must not match La 1 programmes to La 2
      expect(matched.currentProgramme?.title, isNot('La 1 Noticias'));
    });
  });

  group('EpgSmartMatcherService - Guaranteed Synthetic Fallback', () {
    test('generates synthetic programmes when channel is not in XMLTV', () {
      const unknownChannel = ChannelEntity(
        id: 'unknown_ch',
        name: 'Canal Cine Indie',
        urlStream: 'https://stream.com/indie.m3u8',
      );

      final (current, next) = matcherService.generateSyntheticProgrammes(
        unknownChannel,
        currentTime: testNow,
      );

      expect(current.channelId, 'unknown_ch');
      expect(current.title, isNotEmpty);
      expect(current.title.toLowerCase(), contains('directo'));
      expect(current.start.isBefore(testNow) || current.start.isAtSameMomentAs(testNow), isTrue);
      expect(current.stop.isAfter(testNow), isTrue);

      expect(next.channelId, 'unknown_ch');
      expect(next.title, isNotEmpty);
      expect(next.start, current.stop);
      expect(next.stop.isAfter(next.start), isTrue);
    });

    test('matchChannel guarantees currentProgramme and nextProgramme are NEVER null or empty', () {
      const channelWithoutEpg = ChannelEntity(
        id: 'no_epg_1',
        name: 'Canal Comunitario',
        urlStream: 'https://stream.com/comunitario.m3u8',
      );

      final matched = matcherService.matchChannel(
        channel: channelWithoutEpg,
        epgByChannelId: {}, // Empty XMLTV dictionary
        currentTime: testNow,
      );

      expect(matched.currentProgramme, isNotNull);
      expect(matched.nextProgramme, isNotNull);
      expect(matched.currentProgramme!.title, isNotEmpty);
      expect(matched.nextProgramme!.title, isNotEmpty);
      expect(matched.currentProgramme!.start.isBefore(testNow) || matched.currentProgramme!.start.isAtSameMomentAs(testNow), isTrue);
      expect(matched.currentProgramme!.stop.isAfter(testNow), isTrue);
    });

    test('matchAllChannels processes batch and ensures 100% of channels have current and next programmes', () {
      final channels = [
        const ChannelEntity(id: '1', name: 'La 1', urlStream: 'http://1', epgId: 'la1.es'),
        const ChannelEntity(id: '2', name: 'Canal Sin EPG A', urlStream: 'http://2'),
        const ChannelEntity(id: '3', name: 'Canal Sin EPG B', urlStream: 'http://3'),
      ];

      final epgData = {
        'la1.es': [
          EpgProgrammeEntity(
            channelId: 'la1.es',
            title: 'Informativo',
            start: DateTime.utc(2026, 11, 22, 20, 0, 0),
            stop: DateTime.utc(2026, 11, 22, 21, 0, 0),
          ),
          EpgProgrammeEntity(
            channelId: 'la1.es',
            title: 'Serie Prime Time',
            start: DateTime.utc(2026, 11, 22, 21, 0, 0),
            stop: DateTime.utc(2026, 11, 22, 22, 0, 0),
          ),
        ],
      };

      final result = matcherService.matchAllChannels(
        channels: channels,
        epgByChannelId: epgData,
        currentTime: testNow,
      );

      expect(result.length, 3);
      for (final ch in result) {
        expect(ch.currentProgramme, isNotNull);
        expect(ch.nextProgramme, isNotNull);
        expect(ch.currentProgramme!.title, isNotEmpty);
        expect(ch.nextProgramme!.title, isNotEmpty);
      }
      expect(result[0].currentProgramme!.title, 'Informativo');
    });

    test('handles edge case of empty or null channel name safely with generic fallback', () {
      const channelEmptyName = ChannelEntity(
        id: 'empty_name',
        name: '',
        urlStream: 'https://stream.com/empty.m3u8',
      );

      final (current, next) = matcherService.generateSyntheticProgrammes(
        channelEmptyName,
        currentTime: testNow,
      );

      expect(current.title, isNotEmpty);
      expect(next.title, isNotEmpty);
    });
  });
}
