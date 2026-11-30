import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_category.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_channel.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_event.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_event_status.dart';
import 'package:iptv_stream_app/features/dazn/domain/entities/dazn_vod_item.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';

void main() {
  group('DaznEventStatus Domain Entity Tests', () {
    test('defines correct human-readable labels for all statuses', () {
      // Arrange & Act & Assert
      expect(DaznEventStatus.live.label, 'En Directo');
      expect(DaznEventStatus.upcoming.label, 'Próximamente');
      expect(DaznEventStatus.onDemand.label, 'Bajo Demanda');
    });

    test('isLive returns true only for live status', () {
      // Arrange
      const liveStatus = DaznEventStatus.live;
      const upcomingStatus = DaznEventStatus.upcoming;
      const onDemandStatus = DaznEventStatus.onDemand;

      // Act & Assert
      expect(liveStatus.isLive, isTrue);
      expect(upcomingStatus.isLive, isFalse);
      expect(onDemandStatus.isLive, isFalse);
    });

    test('isUpcoming returns true only for upcoming status', () {
      // Arrange
      const liveStatus = DaznEventStatus.live;
      const upcomingStatus = DaznEventStatus.upcoming;
      const onDemandStatus = DaznEventStatus.onDemand;

      // Act & Assert
      expect(upcomingStatus.isUpcoming, isTrue);
      expect(liveStatus.isUpcoming, isFalse);
      expect(onDemandStatus.isUpcoming, isFalse);
    });

    test('isOnDemand returns true only for onDemand status', () {
      // Arrange
      const liveStatus = DaznEventStatus.live;
      const upcomingStatus = DaznEventStatus.upcoming;
      const onDemandStatus = DaznEventStatus.onDemand;

      // Act & Assert
      expect(onDemandStatus.isOnDemand, isTrue);
      expect(liveStatus.isOnDemand, isFalse);
      expect(upcomingStatus.isOnDemand, isFalse);
    });
  });

  group('DaznCategory Domain Entity Tests', () {
    test('defines required categories with correct displayName and slug', () {
      // Arrange & Act & Assert
      expect(DaznCategory.todos.displayName, 'Todos');
      expect(DaznCategory.todos.slug, 'todos');

      expect(DaznCategory.enDirectoAhora.displayName, 'En Directo Ahora');
      expect(DaznCategory.enDirectoAhora.slug, 'en-directo-ahora');

      expect(DaznCategory.futbol.displayName, 'Fútbol');
      expect(DaznCategory.futbol.slug, 'futbol');

      expect(DaznCategory.formula1.displayName, 'Fórmula 1');
      expect(DaznCategory.formula1.slug, 'formula-1');

      expect(DaznCategory.motogp.displayName, 'MotoGP');
      expect(DaznCategory.motogp.slug, 'motogp');

      expect(DaznCategory.baloncesto.displayName, 'Baloncesto');
      expect(DaznCategory.baloncesto.slug, 'baloncesto');

      expect(DaznCategory.boxeoMma.displayName, 'Boxeo y MMA');
      expect(DaznCategory.boxeoMma.slug, 'boxeo-mma');

      expect(DaznCategory.tenis.displayName, 'Tenis');
      expect(DaznCategory.tenis.slug, 'tenis');

      expect(DaznCategory.documentales.displayName, 'Documentales');
      expect(DaznCategory.documentales.slug, 'documentales');
    });

    test('fromSlug resolves standard and alias slugs case-insensitively', () {
      // Arrange & Act & Assert
      expect(DaznCategory.fromSlug('futbol'), DaznCategory.futbol);
      expect(DaznCategory.fromSlug('FUTBOL'), DaznCategory.futbol);
      expect(DaznCategory.fromSlug('formula-1'), DaznCategory.formula1);
      expect(DaznCategory.fromSlug('f1'), DaznCategory.formula1);
      expect(DaznCategory.fromSlug('motogp'), DaznCategory.motogp);
      expect(DaznCategory.fromSlug('en-directo-ahora'), DaznCategory.enDirectoAhora);
      expect(DaznCategory.fromSlug('live'), DaznCategory.enDirectoAhora);
      expect(DaznCategory.fromSlug('todos'), DaznCategory.todos);
    });

    test('fromSlug throws ArgumentError on unknown or invalid slugs', () {
      // Arrange & Act & Assert
      expect(() => DaznCategory.fromSlug('unknown-sport'), throwsA(isA<ArgumentError>()));
      expect(() => DaznCategory.fromSlug(''), throwsA(isA<ArgumentError>()));
      expect(() => DaznCategory.fromSlug('   '), throwsA(isA<ArgumentError>()));
    });

    test('tryFromSlug returns matching category or null safely', () {
      // Arrange & Act & Assert
      expect(DaznCategory.tryFromSlug('futbol'), DaznCategory.futbol);
      expect(DaznCategory.tryFromSlug('f1'), DaznCategory.formula1);
      expect(DaznCategory.tryFromSlug('invalid-slug'), isNull);
      expect(DaznCategory.tryFromSlug(''), isNull);
      expect(DaznCategory.tryFromSlug(null), isNull);
    });
  });

  group('DaznEvent Domain Entity Tests', () {
    test('instantiates with all fields and default status', () {
      // Arrange
      final startTime = DateTime(2026, 11, 22, 21, 0);

      // Act
      final event = DaznEvent(
        id: 'event-01',
        title: 'Real Madrid vs Barcelona',
        competition: 'LaLiga EA Sports',
        subtitle: 'Jornada 14 - El Clásico',
        category: DaznCategory.futbol,
        startTime: startTime,
        channelCallsign: 'DAZN LaLiga',
        thumbnailUrl: 'https://images.dazn.com/event-01.jpg',
      );

      // Assert
      expect(event.id, 'event-01');
      expect(event.title, 'Real Madrid vs Barcelona');
      expect(event.competition, 'LaLiga EA Sports');
      expect(event.subtitle, 'Jornada 14 - El Clásico');
      expect(event.category, DaznCategory.futbol);
      expect(event.startTime, startTime);
      expect(event.endTime, isNull);
      expect(event.status, DaznEventStatus.upcoming);
      expect(event.channelCallsign, 'DAZN LaLiga');
      expect(event.thumbnailUrl, 'https://images.dazn.com/event-01.jpg');
      expect(event.bannerUrl, isNull);
    });

    test('hasStarted evaluates accurately based on startTime relative to now', () {
      // Arrange
      final pastEvent = DaznEvent(
        id: 'ev-past',
        title: 'Past Match',
        competition: 'Premier League',
        category: DaznCategory.futbol,
        startTime: DateTime.now().subtract(const Duration(hours: 1)),
      );
      final futureEvent = DaznEvent(
        id: 'ev-future',
        title: 'Future Match',
        competition: 'Premier League',
        category: DaznCategory.futbol,
        startTime: DateTime.now().add(const Duration(hours: 2)),
      );

      // Act & Assert
      expect(pastEvent.hasStarted, isTrue);
      expect(futureEvent.hasStarted, isFalse);
    });

    test('timeUntilStart returns positive duration for future events and zero for past events', () {
      // Arrange
      final futureEvent = DaznEvent(
        id: 'ev-future',
        title: 'Grand Prix of Monaco',
        competition: 'Fórmula 1',
        category: DaznCategory.formula1,
        startTime: DateTime.now().add(const Duration(minutes: 45)),
      );
      final pastEvent = DaznEvent(
        id: 'ev-past',
        title: 'Grand Prix of Bahrain',
        competition: 'Fórmula 1',
        category: DaznCategory.formula1,
        startTime: DateTime.now().subtract(const Duration(minutes: 30)),
      );

      // Act
      final durationFuture = futureEvent.timeUntilStart;
      final durationPast = pastEvent.timeUntilStart;

      // Assert
      expect(durationFuture.inMinutes, greaterThanOrEqualTo(44));
      expect(durationFuture.inMinutes, lessThanOrEqualTo(46));
      expect(durationPast, Duration.zero);
    });

    test('isLive, isUpcoming, isOnDemand delegate properly to event status', () {
      // Arrange
      final baseTime = DateTime(2026, 11, 22, 18, 0);
      final liveEvent = DaznEvent(
        id: 'ev-live',
        title: 'Live GP',
        competition: 'F1',
        category: DaznCategory.formula1,
        startTime: baseTime,
        status: DaznEventStatus.live,
      );
      final upcomingEvent = DaznEvent(
        id: 'ev-up',
        title: 'Upcoming Match',
        competition: 'LaLiga',
        category: DaznCategory.futbol,
        startTime: baseTime,
        status: DaznEventStatus.upcoming,
      );
      final onDemandEvent = DaznEvent(
        id: 'ev-vod',
        title: 'Match Highlights',
        competition: 'Premier League',
        category: DaznCategory.futbol,
        startTime: baseTime,
        status: DaznEventStatus.onDemand,
      );

      // Act & Assert
      expect(liveEvent.isLive, isTrue);
      expect(liveEvent.isUpcoming, isFalse);
      expect(upcomingEvent.isUpcoming, isTrue);
      expect(upcomingEvent.isLive, isFalse);
      expect(onDemandEvent.isOnDemand, isTrue);
    });

    test('copyWith produces updated immutable copy preserving untouched fields', () {
      // Arrange
      final original = DaznEvent(
        id: 'event-01',
        title: 'Arsenal vs Chelsea',
        competition: 'Premier League',
        subtitle: 'London Derby',
        category: DaznCategory.futbol,
        startTime: DateTime(2026, 11, 22, 17, 30),
        status: DaznEventStatus.upcoming,
        channelCallsign: 'DAZN 1',
      );

      // Act
      final updated = original.copyWith(
        status: DaznEventStatus.live,
        subtitle: 'London Derby - Live 2nd Half',
      );

      // Assert
      expect(identical(original, updated), isFalse);
      expect(updated.id, original.id);
      expect(updated.title, original.title);
      expect(updated.competition, original.competition);
      expect(updated.category, original.category);
      expect(updated.startTime, original.startTime);
      expect(updated.channelCallsign, original.channelCallsign);
      expect(updated.status, DaznEventStatus.live);
      expect(updated.subtitle, 'London Derby - Live 2nd Half');
      expect(original.status, DaznEventStatus.upcoming); // Original unaffected
    });

    test('equality and hashCode verify value equivalence between instances', () {
      // Arrange
      final time = DateTime(2026, 11, 22, 15, 0);
      final event1 = DaznEvent(
        id: 'e1',
        title: 'MotoGP GP de la Comunitat Valenciana',
        competition: 'MotoGP',
        category: DaznCategory.motogp,
        startTime: time,
        status: DaznEventStatus.live,
      );
      final event2 = DaznEvent(
        id: 'e1',
        title: 'MotoGP GP de la Comunitat Valenciana',
        competition: 'MotoGP',
        category: DaznCategory.motogp,
        startTime: time,
        status: DaznEventStatus.live,
      );
      final differentEvent = event1.copyWith(id: 'e2');

      // Act & Assert
      expect(event1, equals(event2));
      expect(event1.hashCode, equals(event2.hashCode));
      expect(event1, isNot(equals(differentEvent)));
    });
  });

  group('DaznChannel Domain Entity Tests', () {
    test('instantiates with all fields', () {
      // Arrange & Act
      const channel = DaznChannel(
        id: 'ch-dazn-1',
        name: 'DAZN 1 Bar',
        callsign: 'DAZN 1',
        logoUrl: 'https://logos.dazn.com/dazn1.png',
        streamUrl: 'https://stream.dazn.com/dazn1.m3u8',
        category: DaznCategory.futbol,
      );

      // Assert
      expect(channel.id, 'ch-dazn-1');
      expect(channel.name, 'DAZN 1 Bar');
      expect(channel.callsign, 'DAZN 1');
      expect(channel.logoUrl, 'https://logos.dazn.com/dazn1.png');
      expect(channel.streamUrl, 'https://stream.dazn.com/dazn1.m3u8');
      expect(channel.category, DaznCategory.futbol);
    });

    test('is4K detects 4K UHD resolutions accurately from channel name or callsign', () {
      // Arrange
      const channel4KName = DaznChannel(
        id: 'ch-4k-1',
        name: 'DAZN F1 4K UHD',
        callsign: 'DAZN F1',
      );
      const channel4KCallsign = DaznChannel(
        id: 'ch-4k-2',
        name: 'DAZN Eventos Especial',
        callsign: 'DAZN 1 4K',
      );
      const channelUhdName = DaznChannel(
        id: 'ch-4k-3',
        name: 'DAZN LaLiga UHD Directo',
        callsign: 'DAZN LaLiga',
      );
      const channel2160Name = DaznChannel(
        id: 'ch-4k-4',
        name: 'DAZN Premier [2160p]',
        callsign: 'DAZN Premier',
      );
      const channelHd = DaznChannel(
        id: 'ch-hd',
        name: 'DAZN 1 HD 1080p',
        callsign: 'DAZN 1',
      );

      // Act & Assert
      expect(channel4KName.is4K, isTrue);
      expect(channel4KCallsign.is4K, isTrue);
      expect(channelUhdName.is4K, isTrue);
      expect(channel2160Name.is4K, isTrue);
      expect(channelHd.is4K, isFalse);
    });

    test('copyWith returns updated immutable copy of DaznChannel', () {
      // Arrange
      const original = DaznChannel(
        id: 'ch-f1',
        name: 'DAZN F1',
        callsign: 'DAZN F1',
        category: DaznCategory.formula1,
      );

      // Act
      final updated = original.copyWith(
        name: 'DAZN F1 4K Ultra',
        streamUrl: 'https://stream.dazn.com/f1_4k.m3u8',
      );

      // Assert
      expect(identical(original, updated), isFalse);
      expect(updated.id, original.id);
      expect(updated.callsign, original.callsign);
      expect(updated.category, original.category);
      expect(updated.name, 'DAZN F1 4K Ultra');
      expect(updated.streamUrl, 'https://stream.dazn.com/f1_4k.m3u8');
      expect(original.streamUrl, isNull);
    });

    test('equality and hashCode work properly for DaznChannel', () {
      // Arrange
      const ch1 = DaznChannel(
        id: 'ch-1',
        name: 'DAZN 1',
        callsign: 'DAZN 1',
        category: DaznCategory.futbol,
      );
      const ch2 = DaznChannel(
        id: 'ch-1',
        name: 'DAZN 1',
        callsign: 'DAZN 1',
        category: DaznCategory.futbol,
      );
      final ch3 = ch1.copyWith(name: 'DAZN 2');

      // Act & Assert
      expect(ch1, equals(ch2));
      expect(ch1.hashCode, equals(ch2.hashCode));
      expect(ch1, isNot(equals(ch3)));
    });
  });

  group('DaznVodItem Domain Entity Tests', () {
    test('instantiates with all fields and default rating', () {
      // Arrange & Act
      final vodItem = DaznVodItem(
        id: 'vod-f1-review',
        title: 'F1 2026 Season Review',
        description: 'Full recap of the 2026 Formula 1 championship battle.',
        category: DaznCategory.formula1,
        duration: const Duration(minutes: 95),
        thumbnailUrl: 'https://images.dazn.com/vod-f1.jpg',
        streamUrl: 'https://vod.dazn.com/f1_review.mp4',
        releaseDate: DateTime(2026, 11, 20),
        rating: 9.1,
      );

      // Assert
      expect(vodItem.id, 'vod-f1-review');
      expect(vodItem.title, 'F1 2026 Season Review');
      expect(vodItem.description, contains('2026 Formula 1'));
      expect(vodItem.category, DaznCategory.formula1);
      expect(vodItem.duration, const Duration(minutes: 95));
      expect(vodItem.thumbnailUrl, 'https://images.dazn.com/vod-f1.jpg');
      expect(vodItem.streamUrl, 'https://vod.dazn.com/f1_review.mp4');
      expect(vodItem.releaseDate, DateTime(2026, 11, 20));
      expect(vodItem.rating, 9.1);
    });

    test('toMediaEntity accurately converts DaznVodItem with PlatformBadge.dazn badge', () {
      // Arrange
      final vodItem = DaznVodItem(
        id: 'vod-el-clasico-doc',
        title: 'El Clásico: Anatomía de una Rivalidad',
        description: 'Documental exclusivo DAZN sobre la historia de El Clásico.',
        category: DaznCategory.documentales,
        duration: const Duration(minutes: 60),
        thumbnailUrl: 'https://images.dazn.com/clasico_thumb.jpg',
        streamUrl: 'https://vod.dazn.com/clasico.mp4',
        releaseDate: DateTime(2026, 10, 15),
        rating: 8.8,
      );

      // Act
      final media = vodItem.toMediaEntity();

      // Assert
      expect(media, isA<MediaEntity>());
      expect(media.id, 'vod-el-clasico-doc');
      expect(media.title, 'El Clásico: Anatomía de una Rivalidad');
      expect(media.overview, 'Documental exclusivo DAZN sobre la historia de El Clásico.');
      expect(media.posterUrl, 'https://images.dazn.com/clasico_thumb.jpg');
      expect(media.streamUrl, 'https://vod.dazn.com/clasico.mp4');
      expect(media.genre, DaznCategory.documentales.displayName);
      expect(media.platform, PlatformBadge.dazn);
      expect(media.rating, 8.8);
      expect(media.releaseYear, 2026);
      expect(media.type, MediaType.movie);
    });

    test('copyWith returns updated immutable copy of DaznVodItem', () {
      // Arrange
      const original = DaznVodItem(
        id: 'vod-motogp',
        title: 'MotoGP Highlights',
        category: DaznCategory.motogp,
        rating: 7.5,
      );

      // Act
      final updated = original.copyWith(
        title: 'MotoGP Valencia GP - Resumen Completo',
        rating: 8.5,
      );

      // Assert
      expect(identical(original, updated), isFalse);
      expect(updated.id, original.id);
      expect(updated.category, original.category);
      expect(updated.title, 'MotoGP Valencia GP - Resumen Completo');
      expect(updated.rating, 8.5);
      expect(original.title, 'MotoGP Highlights');
    });

    test('equality and hashCode confirm value equivalence between instances', () {
      // Arrange
      const item1 = DaznVodItem(
        id: 'vod-01',
        title: 'DAZN Heroes: Fernando Alonso',
        category: DaznCategory.documentales,
        rating: 9.5,
      );
      const item2 = DaznVodItem(
        id: 'vod-01',
        title: 'DAZN Heroes: Fernando Alonso',
        category: DaznCategory.documentales,
        rating: 9.5,
      );
      final item3 = item1.copyWith(id: 'vod-02');

      // Act & Assert
      expect(item1, equals(item2));
      expect(item1.hashCode, equals(item2.hashCode));
      expect(item1, isNot(equals(item3)));
    });
  });
}
