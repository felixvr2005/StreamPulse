import '../../domain/entities/media_entity.dart';

/// Directorio determinista en memoria (0 ms) que vincula los IDs curados con
/// sus identificadores oficiales IMDb verificados en TMDB.
class CuratedImdbDirectory {
  CuratedImdbDirectory._();

  static final RegExp _imdbRegex = RegExp(r'(tt\d{6,})');

  static const Map<String, String> curatedImdbIds = {
    'crunchy-attack-on-titan': 'tt2560140',
    'crunchy-chainsaw-man': 'tt13616990',
    'crunchy-death-note': 'tt0877057',
    'crunchy-demon-slayer': 'tt9335498',
    'crunchy-dragon-ball-super': 'tt4644488',
    'crunchy-frieren': 'tt22248376',
    'crunchy-jujutsu-0': 'tt14331144',
    'crunchy-jujutsu-kaisen': 'tt12343534',
    'crunchy-mugen-train': 'tt11032374',
    'crunchy-my-hero-academia': 'tt5626028',
    'crunchy-naruto-shippuden': 'tt0988824',
    'crunchy-one-piece': 'tt0388629',
    'crunchy-solo-leveling': 'tt21209876',
    'crunchy-spy-x-family': 'tt13706018',
    'crunchy-suzume': 'tt16428256',
    'crunchy-vinland-saga': 'tt10233448',
    'disney-andor': 'tt9253284',
    'disney-avengers-endgame': 'tt4154796',
    'disney-coco': 'tt2380307',
    'disney-deadpool-wolverine': 'tt6263850',
    'disney-encanto': 'tt2953050',
    'disney-frozen-2': 'tt4520988',
    'disney-inside-out-2': 'tt22022452',
    'disney-loki': 'tt9140554',
    'disney-the-lion-king': 'tt0110357',
    'disney-the-mandalorian': 'tt8111088',
    'disney-wandavision': 'tt9140560',
    'hbo-band-of-brothers': 'tt0185906',
    'hbo-barbie': 'tt1517268',
    'hbo-barry': 'tt5348176',
    'hbo-chernobyl': 'tt7366338',
    'hbo-dark-knight': 'tt0468569',
    'hbo-dune-1': 'tt1160419',
    'hbo-dune-2': 'tt15239678',
    'hbo-euphoria': 'tt8772296',
    'hbo-game-of-thrones': 'tt0944947',
    'hbo-harry-potter-1': 'tt0241527',
    'hbo-house-of-the-dragon': 'tt11198330',
    'hbo-interstellar': 'tt0816692',
    'hbo-joker': 'tt7286456',
    'hbo-oppenheimer': 'tt15398776',
    'hbo-penguin': 'tt15435876',
    'hbo-succession': 'tt7660850',
    'hbo-the-batman': 'tt1877830',
    'hbo-the-last-of-us': 'tt3581920',
    'hbo-the-matrix': 'tt0133093',
    'hbo-the-sopranos': 'tt0141842',
    'hbo-the-wire': 'tt0306414',
    'hbo-true-detective': 'tt2356777',
    'hbo-westworld': 'tt0475784',
    'hbo-white-lotus': 'tt13406094',
    'nflx-berlin': 'tt16288804',
    'nflx-better-call-saul': 'tt3032476',
    'nflx-bird-box': 'tt2737304',
    'nflx-black-mirror': 'tt2085059',
    'nflx-breaking-bad': 'tt0903747',
    'nflx-casa-papel': 'tt6468322',
    'nflx-cobra-kai': 'tt7221388',
    'nflx-dark': 'tt5753856',
    'nflx-elite': 'tt7134908',
    'nflx-extraction': 'tt8936646',
    'nflx-extraction-2': 'tt12263384',
    'nflx-glass-onion': 'tt11564570',
    'nflx-irishman': 'tt1302006',
    'nflx-lupin': 'tt2531336',
    'nflx-mindhunter': 'tt5290382',
    'nflx-narcos': 'tt2707408',
    'nflx-ozark': 'tt5071412',
    'nflx-peaky-blinders': 'tt2442560',
    'nflx-red-notice': 'tt7991608',
    'nflx-roma': 'tt6155172',
    'nflx-society-snow': 'tt16277242',
    'nflx-squid-game': 'tt10919420',
    'nflx-stranger-things': 'tt4574334',
    'nflx-the-crown': 'tt4786824',
    'nflx-the-witcher': 'tt5180504',
    'nflx-wednesday': 'tt13443470',
    'prm-air': 'tt16419074',
    'prm-bosch': 'tt3502248',
    'prm-creed-3': 'tt11145118',
    'prm-fallout': 'tt12637874',
    'prm-fleabag': 'tt5687612',
    'prm-gen-v': 'tt13159924',
    'prm-good-omens': 'tt1869454',
    'prm-grand-tour': 'tt5712554',
    'prm-idea-of-you': 'tt9466114',
    'prm-invincible': 'tt6741278',
    'prm-jack-ryan': 'tt5057054',
    'prm-lotr-fellowship': 'tt0120737',
    'prm-lotr-return': 'tt0167260',
    'prm-mrs-maisel': 'tt5788792',
    'prm-reacher': 'tt9288030',
    'prm-rings-of-power': 'tt7631058',
    'prm-road-house': 'tt3359350',
    'prm-saltburn': 'tt17351924',
    'prm-the-boys': 'tt1190634',
    'prm-upload': 'tt7826376',
    'prm-wheel-of-time': 'tt7462410',
    'prm-without-remorse': 'tt0499097',
    'prm-world-war-z': 'tt0816711',
  };

  /// Extrae un IMDb ID sin latencia de red desde el directorio curado o campos de la entidad.
  static String extractDirect(MediaEntity media) {
    final known = curatedImdbIds[media.id];
    if (known != null && known.isNotEmpty) return known;
    final candidates = <String?>[
      media.id,
      media.posterUrl,
      media.backdropUrl,
      media.logoUrl,
      ...media.seasons.expand(
        (s) => s.episodes.expand((ep) => [ep.id, ep.thumbnailUrl]),
      ),
    ];
    for (final src in candidates) {
      if (src == null || src.isEmpty) continue;
      final match = _imdbRegex.firstMatch(src);
      if (match != null && match.group(1) != null) {
        return match.group(1)!;
      }
    }
    return '';
  }
}
