import '../../domain/entities/dazn_category.dart';
import '../../domain/entities/dazn_channel.dart';
import '../../domain/entities/dazn_event.dart';
import '../../domain/entities/dazn_event_status.dart';
import '../../domain/entities/dazn_vod_item.dart';

class DaznStaticCatalogData {
  const DaznStaticCatalogData._();

  static const String _spainLogos =
      'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain';

  static List<DaznChannel> get defaultChannels => const [
        DaznChannel(
          id: 'dazn-f1-4k',
          name: 'DAZN F1 4K UHD',
          callsign: 'DAZN F1',
          logoUrl: '$_spainLogos/dazn-f1-es.png',
          category: DaznCategory.formula1,
        ),
        DaznChannel(
          id: 'dazn-laliga-1',
          name: 'DAZN LaLiga 1080p FHD',
          callsign: 'DAZN LaLiga',
          logoUrl: '$_spainLogos/dazn-laliga-es.png',
          category: DaznCategory.futbol,
        ),
        DaznChannel(
          id: 'dazn-laliga-2',
          name: 'DAZN LaLiga 2 HD',
          callsign: 'DAZN LaLiga 2',
          logoUrl: '$_spainLogos/dazn-laliga-2-es.png',
          category: DaznCategory.futbol,
        ),
        DaznChannel(
          id: 'dazn-1',
          name: 'DAZN 1 HD',
          callsign: 'DAZN 1',
          logoUrl: '$_spainLogos/dazn-1-es.png',
          category: DaznCategory.enDirectoAhora,
        ),
        DaznChannel(
          id: 'dazn-2',
          name: 'DAZN 2 HD',
          callsign: 'DAZN 2',
          logoUrl: '$_spainLogos/dazn-2-es.png',
          category: DaznCategory.motogp,
        ),
        DaznChannel(
          id: 'dazn-3',
          name: 'DAZN 3 HD',
          callsign: 'DAZN 3',
          logoUrl: '$_spainLogos/dazn-3-es.png',
          category: DaznCategory.baloncesto,
        ),
        DaznChannel(
          id: 'dazn-4',
          name: 'DAZN 4 HD',
          callsign: 'DAZN 4',
          logoUrl: '$_spainLogos/dazn-4-es.png',
          category: DaznCategory.boxeoMma,
        ),
      ];

  static List<DaznEvent> get defaultEvents {
    final now = DateTime.now();
    return [
      DaznEvent(
        id: 'ev-f1-gp-live',
        title: 'Gran Premio de España - Carrera',
        competition: 'Fórmula 1',
        subtitle: 'Circuito de Barcelona-Catalunya',
        category: DaznCategory.formula1,
        startTime: now.subtract(const Duration(minutes: 35)),
        status: DaznEventStatus.live,
        channelCallsign: 'DAZN F1',
        bannerUrl: 'https://image.tmdb.org/t/p/w780/xefmNmSGCApfRPaqhIRTaAjFlpo.jpg',
      ),
      DaznEvent(
        id: 'ev-laliga-derbi',
        title: 'Real Madrid vs Atlético de Madrid',
        competition: 'LaLiga EA Sports',
        subtitle: 'Derbi Madrileño - Santiago Bernabéu',
        category: DaznCategory.futbol,
        startTime: now.add(const Duration(hours: 1, minutes: 45)),
        status: DaznEventStatus.upcoming,
        channelCallsign: 'DAZN LaLiga',
        bannerUrl: 'https://image.tmdb.org/t/p/w780/nrJZlruHH03ugsQJCpJxeygX2wg.jpg',
      ),
      DaznEvent(
        id: 'ev-premier-arsenal-chelsea',
        title: 'Arsenal vs Chelsea',
        competition: 'Premier League',
        subtitle: 'Emirates Stadium - London Derby',
        category: DaznCategory.futbol,
        startTime: now.add(const Duration(hours: 4)),
        status: DaznEventStatus.upcoming,
        channelCallsign: 'DAZN 1',
        bannerUrl: '$_spainLogos/dazn-1-es.png',
      ),
      DaznEvent(
        id: 'ev-motogp-valencia',
        title: 'Gran Premio de Valencia - Carrera',
        competition: 'MotoGP',
        subtitle: 'Circuit Ricardo Tormo',
        category: DaznCategory.motogp,
        startTime: now.add(const Duration(hours: 6)),
        status: DaznEventStatus.upcoming,
        channelCallsign: 'DAZN 2',
        bannerUrl: 'https://image.tmdb.org/t/p/w780/bmtG23xBvfmT1fNHIrwoG3wOjbB.jpg',
      ),
      DaznEvent(
        id: 'ev-boxing-title-fight',
        title: 'Canelo Álvarez vs David Benavidez',
        competition: 'Boxeo Campeonato Mundial',
        subtitle: 'T-Mobile Arena, Las Vegas',
        category: DaznCategory.boxeoMma,
        startTime: now.add(const Duration(hours: 12)),
        status: DaznEventStatus.upcoming,
        channelCallsign: 'DAZN 1',
        bannerUrl: 'https://image.tmdb.org/t/p/w780/kODNw6GJNdgldUMEhKPlCw8wQCr.jpg',
      ),
    ];
  }

  static List<DaznVodItem> get defaultVodItems => List.unmodifiable([
        DaznVodItem(
          id: 'vod-dazn-f1-alonso',
          title: 'Fernando Alonso: El Retorno de la Leyenda',
          description:
              'Documental original de DAZN sobre la trayectoria, resiliencia y hambre de victoria del bicampeón mundial asturiano.',
          category: DaznCategory.formula1,
          duration: const Duration(minutes: 82),
          thumbnailUrl: 'https://image.tmdb.org/t/p/w780/xefmNmSGCApfRPaqhIRTaAjFlpo.jpg',
          releaseDate: DateTime(2026, 3, 1),
          rating: 9.4,
        ),
        DaznVodItem(
          id: 'vod-dazn-clasico-history',
          title: 'El Clásico: Anatomía de una Rivalidad Centenaria',
          description:
              'Un viaje cinematográfico por los enfrentamientos más icónicos de Real Madrid y FC Barcelona contados por sus protagonistas.',
          category: DaznCategory.futbol,
          duration: const Duration(minutes: 65),
          thumbnailUrl: 'https://image.tmdb.org/t/p/w780/nrJZlruHH03ugsQJCpJxeygX2wg.jpg',
          releaseDate: DateTime(2026, 4, 15),
          rating: 8.9,
        ),
        DaznVodItem(
          id: 'vod-dazn-motogp-champions',
          title: 'MotoGP: Marc Márquez al Límite',
          description:
              'El regreso más difícil de la historia del motociclismo moderno. Pasión, cirugías y el camino hacia la gloria.',
          category: DaznCategory.motogp,
          duration: const Duration(minutes: 70),
          thumbnailUrl: 'https://image.tmdb.org/t/p/w780/bmtG23xBvfmT1fNHIrwoG3wOjbB.jpg',
          releaseDate: DateTime(2026, 5, 20),
          rating: 9.1,
        ),
        DaznVodItem(
          id: 'vod-dazn-boxing-gold',
          title: 'Noches de KO: Los Mejores Asaltos del Año',
          description:
              'Recopilación con los nocauts más espectaculares y brutales del circuito mundial de boxeo y artes marciales mixtas.',
          category: DaznCategory.boxeoMma,
          duration: const Duration(minutes: 45),
          thumbnailUrl: 'https://image.tmdb.org/t/p/w780/kODNw6GJNdgldUMEhKPlCw8wQCr.jpg',
          releaseDate: DateTime(2026, 2, 10),
          rating: 8.5,
        ),
      ]);
}
