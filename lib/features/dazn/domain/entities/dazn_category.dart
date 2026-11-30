enum DaznCategory {
  todos(displayName: 'Todos', slug: 'todos'),
  enDirectoAhora(displayName: 'En Directo Ahora', slug: 'en-directo-ahora'),
  futbol(displayName: 'Fútbol', slug: 'futbol'),
  formula1(displayName: 'Fórmula 1', slug: 'formula-1'),
  motogp(displayName: 'MotoGP', slug: 'motogp'),
  baloncesto(displayName: 'Baloncesto', slug: 'baloncesto'),
  boxeoMma(displayName: 'Boxeo y MMA', slug: 'boxeo-mma'),
  tenis(displayName: 'Tenis', slug: 'tenis'),
  documentales(displayName: 'Documentales', slug: 'documentales');

  final String displayName;
  final String slug;

  const DaznCategory({
    required this.displayName,
    required this.slug,
  });

  static DaznCategory fromSlug(String slug) {
    final cat = tryFromSlug(slug);
    if (cat == null) {
      throw ArgumentError('Unknown category slug: "$slug"');
    }
    return cat;
  }

  static DaznCategory? tryFromSlug(String? slug) {
    if (slug == null) return null;
    final normalized = slug.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    if (normalized == 'f1') return DaznCategory.formula1;
    if (normalized == 'live') return DaznCategory.enDirectoAhora;

    for (final c in DaznCategory.values) {
      if (c.slug.toLowerCase() == normalized) {
        return c;
      }
    }
    return null;
  }
}
