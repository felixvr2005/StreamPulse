enum SportsCompetition {
  laLiga(
    code: 'PD',
    displayName: 'LaLiga EA Sports',
    icon: 'assets/icons/sports/laliga.png',
    isFootball: true,
  ),
  championsLeague(
    code: 'CL',
    displayName: 'UEFA Champions League',
    icon: 'assets/icons/sports/champions.png',
    isFootball: true,
  ),
  premierLeague(
    code: 'PL',
    displayName: 'Premier League',
    icon: 'assets/icons/sports/premier.png',
    isFootball: true,
  ),
  serieA(
    code: 'SA',
    displayName: 'Serie A',
    icon: 'assets/icons/sports/serie_a.png',
    isFootball: true,
  ),
  bundesliga(
    code: 'BL1',
    displayName: 'Bundesliga',
    icon: 'assets/icons/sports/bundesliga.png',
    isFootball: true,
  ),
  copaDelRey(
    code: 'CDR',
    displayName: 'Copa del Rey',
    icon: 'assets/icons/sports/copa_del_rey.png',
    isFootball: true,
  ),
  f1(
    code: 'F1',
    displayName: 'Fórmula 1',
    icon: 'assets/icons/sports/f1.png',
    isFootball: false,
  ),
  motogp(
    code: 'MOTOGP',
    displayName: 'MotoGP',
    icon: 'assets/icons/sports/motogp.png',
    isFootball: false,
  );

  final String code;
  final String displayName;
  final String icon;
  final bool isFootball;

  const SportsCompetition({
    required this.code,
    required this.displayName,
    required this.icon,
    required this.isFootball,
  });

  bool get isMotorsport => !isFootball;

  static SportsCompetition fromCode(String code) {
    final match = tryFromCode(code);
    if (match != null) return match;
    throw ArgumentError('Unknown competition code: $code');
  }

  static SportsCompetition? tryFromCode(String? code) {
    if (code == null || code.trim().isEmpty) return null;
    final normalized = code.trim().toUpperCase();
    for (final competition in values) {
      if (competition.code.toUpperCase() == normalized) {
        return competition;
      }
    }
    return null;
  }
}
