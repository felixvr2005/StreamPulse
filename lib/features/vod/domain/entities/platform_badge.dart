enum PlatformBadge {
  netflix(
    'Netflix',
    0xFFE50914,
    'N',
    logoUrl: 'https://image.tmdb.org/t/p/original/rK1KljqmbvO9HQa1PBFLILWah72.png',
  ),
  primeVideo(
    'Prime Video',
    0xFF00A8E1,
    'PRIME',
    logoUrl: 'https://image.tmdb.org/t/p/original/gMZdpavHmxFNnLpMHwVxfqeux2g.png',
  ),
  hboMax(
    'HBO Max',
    0xFF5822B4,
    'MAX',
    logoUrl: 'https://image.tmdb.org/t/p/original/skypuy7SXuugIQeYg0IglmzoKaS.png',
  ),
  disneyPlus(
    'Disney+',
    0xFF113CCF,
    'DISNEY+',
    logoUrl: 'https://image.tmdb.org/t/p/original/5eZ872CghnHFLB1j8grszbrx0dx.png',
  ),
  appleTv(
    'Apple TV+',
    0xFF434343,
    'APPLE TV+',
    logoUrl: 'https://image.tmdb.org/t/p/original/v9SnyvYt0U3KGgBH3Sbh3z4yODe.png',
  ),
  skyShowtime(
    'SkyShowtime',
    0xFF0A4D9B,
    'SKYSHOWTIME',
    logoUrl: 'https://image.tmdb.org/t/p/original/ube1pVpP3FklRkeyQjlDkkC3tL2.png',
  ),
  movistarPlus(
    'Movistar Plus+',
    0xFF00579B,
    'MOVISTAR+',
    logoUrl: 'https://image.tmdb.org/t/p/original/53JKjrhdG4z8DQ4pfdbHoAgPWeO.png',
  ),
  atresplayer(
    'Atresplayer',
    0xFFFF5E00,
    'ATRESPLAYER',
    logoUrl: 'https://image.tmdb.org/t/p/original/sTt38jJ08bqjtnCnHvHtwswm5jb.png',
  ),
  filmin(
    'Filmin',
    0xFF00FFA3,
    'FILMIN',
    logoUrl: 'https://image.tmdb.org/t/p/original/pQ3G3Ts5SWjy3Ds4Y6QZWoZFAKJ.png',
  ),
  rtvePlay(
    'RTVE Play',
    0xFFFF6B00,
    'RTVE',
    logoUrl: 'https://image.tmdb.org/t/p/original/mIzSmIvHEcSmqqB77wjDdUiaN8C.png',
  ),
  crunchyroll(
    'Crunchyroll',
    0xFFF47521,
    'CRUNCHYROLL',
    logoUrl: 'https://image.tmdb.org/t/p/original/uFL3c4Cq8M6WoLymlC5Y8bmGytV.png',
  ),
  dazn(
    'DAZN',
    0xFFF7F700,
    'DAZN',
    logoUrl: 'https://raw.githubusercontent.com/tv-logo/tv-logos/main/countries/spain/dazn-es.png',
  ),
  general('VOD', 0xFF333333, 'VOD');

  final String label;
  final int colorValue;
  final String tag;
  final String? logoUrl;

  const PlatformBadge(this.label, this.colorValue, this.tag, {this.logoUrl});

  /// Detección automática de plataforma en base a nombres de categorías o tags
  static PlatformBadge detect(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('netflix')) return PlatformBadge.netflix;
    if (lower.contains('hbo') || lower.contains('max')) return PlatformBadge.hboMax;
    if (lower.contains('prime') || lower.contains('amazon')) return PlatformBadge.primeVideo;
    if (lower.contains('disney')) return PlatformBadge.disneyPlus;
    if (lower.contains('apple')) return PlatformBadge.appleTv;
    if (lower.contains('skyshowtime')) return PlatformBadge.skyShowtime;
    if (lower.contains('movistar')) return PlatformBadge.movistarPlus;
    if (lower.contains('atres')) return PlatformBadge.atresplayer;
    if (lower.contains('filmin')) return PlatformBadge.filmin;
    if (lower.contains('rtve')) return PlatformBadge.rtvePlay;
    if (lower.contains('crunchyroll') || lower.contains('anime')) return PlatformBadge.crunchyroll;
    if (lower.contains('dazn')) return PlatformBadge.dazn;
    return PlatformBadge.general;
  }
}
