import '../../domain/entities/channel_entity.dart';

class ChannelCategorizer {
  /// Categorías complementarias y su orden oficial de presentación en la UI
  static const List<String> orderedCategories = [
    'Fútbol Internacional & Directos',
    'Motor (F1 & MotoGP)',
    'Deportes',
    'TV Nacional (España)',
    'Cine & Películas',
    'Series & Ficción',
    'Autonómicos / Regionales',
    'Infantil & Familia',
    'Documentales & Naturaleza',
    'Música & Entretenimiento',
    'Noticias & Información',
    'Internacional',
    'General',
  ];

  /// Clasifica inteligentemente un canal analizando su nombre y metadatos
  static String categorize(ChannelEntity channel) {
    final name = channel.name.toLowerCase();
    final rawCat = channel.category.toLowerCase();

    // 1. Motor (F1 & MotoGP) - Máxima prioridad para evitar que caigan en infantil o dibujos
    if (name.contains('f1') ||
        name.contains('formula 1') ||
        name.contains('formula 2') ||
        name.contains('motogp') ||
        name.contains('moto gp') ||
        name.contains('moto 2') ||
        name.contains('moto 3') ||
        name.contains('superbike') ||
        name.contains('motorsport') ||
        name.contains('red bull tv') ||
        name.contains('wrc') ||
        name.contains('rally') ||
        name.contains('dazn motor') ||
        name.contains('dazn f1')) {
      return 'Motor (F1 & MotoGP)';
    }

    // 2. Fútbol Internacional & Directos
    if (name.contains('laliga') ||
        name.contains('la liga') ||
        name.contains('champions') ||
        name.contains('premier league') ||
        name.contains('serie a') ||
        name.contains('bundesliga') ||
        name.contains('gol play') ||
        name.contains('gol tv') ||
        name.contains('real madrid tv') ||
        name.contains('barça tv') ||
        name.contains('barca tv') ||
        name.contains('movistar liga') ||
        name.contains('movistar campeones') ||
        name.contains('dazn la liga') ||
        rawCat.contains('futbol') ||
        rawCat.contains('fútbol')) {
      return 'Fútbol Internacional & Directos';
    }

    // 3. Otros Deportes
    if (name.contains('teledeporte') ||
        name.contains('tde') ||
        name.contains('eurosport') ||
        name.contains('marca tv') ||
        name.contains('dazn') ||
        name.contains('nba') ||
        name.contains('acb') ||
        name.contains('ufc') ||
        name.contains('wwe') ||
        rawCat.contains('deport') ||
        rawCat.contains('sport')) {
      return 'Deportes';
    }

    // 4. Autonómicos / Regionales (Canal Sur, TV3, Telemadrid, ETB, TVG, etc.)
    if (name.contains('canal sur') ||
        name.contains('andaluc') ||
        name.contains('telemadrid') ||
        name.contains('laotra') ||
        name.contains('tv3') ||
        name.contains('3/24') ||
        name.contains('esport3') ||
        name.contains('3cat') ||
        name.contains('etb') ||
        name.contains('tvg') ||
        name.contains('galicia tv') ||
        name.contains('à punt') ||
        name.contains('a punt') ||
        name.contains('cmm') ||
        name.contains('castilla-la mancha') ||
        name.contains('7rm') ||
        name.contains('murcia') ||
        name.contains('canal extremadura') ||
        name.contains('aragon tv') ||
        name.contains('aragón tv') ||
        name.contains('rtpa') ||
        name.contains('asturias') ||
        name.contains('ib3') ||
        name.contains('balear') ||
        name.contains('rtvc') ||
        name.contains('canarias') ||
        name.contains('cyltv') ||
        name.contains('betis tv') ||
        name.contains('sevilla fc') ||
        rawCat.contains('autonom') ||
        rawCat.contains('regional')) {
      return 'Autonómicos / Regionales';
    }

    // 5. Infantil & Familia (Clan, Boing, Disney, etc.)
    if (name.contains('clan') ||
        name.contains('boing') ||
        name.contains('disney') ||
        name.contains('nickelodeon') ||
        name.contains('nick jr') ||
        name.contains('cartoon') ||
        name.contains('pocoyo') ||
        name.contains('baby') ||
        name.contains('super3') ||
        name.contains('sx3') ||
        name.contains('topper') ||
        rawCat.contains('infantil') ||
        rawCat.contains('kids') ||
        rawCat.contains('animaci')) {
      return 'Infantil & Familia';
    }

    // 6. TV Nacional (España)
    if (name == 'la 1' ||
        name.startsWith('la 1 ') ||
        name.contains('la 1 hd') ||
        name == 'la 2' ||
        name.startsWith('la 2 ') ||
        name.contains('la 2 hd') ||
        name.contains('antena 3') ||
        name.contains('cuatro') ||
        name.contains('telecinco') ||
        name.contains('la sexta') ||
        name.contains('lasexta') ||
        name.contains('trece') ||
        name.contains('intereconomia') ||
        name.contains('ten tv') ||
        name == 'ten' ||
        name.contains('dkiss') ||
        name.contains('bemad') ||
        name.contains('be mad') ||
        name.contains('neox') ||
        name.contains('nova') ||
        name.contains('mega') ||
        name.contains('energy') ||
        name.contains('fdf') ||
        name.contains('factoria de ficcion') ||
        name.contains('divinity')) {
      return 'TV Nacional (España)';
    }

    // 7. Cine & Películas
    if (name.contains('cine') ||
        name.contains('cinema') ||
        name.contains('movie') ||
        name.contains('hollywood') ||
        name.contains('paramount') ||
        name.contains('tcm') ||
        name.contains('dark') ||
        name.contains('bom cine') ||
        name.contains('somos') ||
        rawCat.contains('cine') ||
        rawCat.contains('movie') ||
        rawCat.contains('film')) {
      return 'Cine & Películas';
    }

    // 8. Series & Ficción
    if (name.contains('serie') ||
        name.contains('axn') ||
        name.contains('calle 13') ||
        name.contains('star channel') ||
        name.contains('fox') ||
        name.contains('syfy') ||
        name.contains('warner tv') ||
        name.contains('tnt') ||
        name.contains('cosmo') ||
        name.contains('amc') ||
        rawCat.contains('series')) {
      return 'Series & Ficción';
    }

    // 9. Documentales & Naturaleza
    if (name.contains('discovery') ||
        name.contains('national geographic') ||
        name.contains('nat geo') ||
        name.contains('historia') ||
        name.contains('odisea') ||
        name.contains('dmax') ||
        name.contains('viajar') ||
        name.contains('crime') ||
        name.contains('investigation') ||
        rawCat.contains('docu')) {
      return 'Documentales & Naturaleza';
    }

    // 10. Música & Entretenimiento
    if (name.contains('mtv') ||
        name.contains('kiss tv') ||
        name.contains('hit tv') ||
        name.contains('sol musica') ||
        name.contains('deluxe music') ||
        name.contains('music') ||
        name.contains('radio') ||
        rawCat.contains('music')) {
      return 'Música & Entretenimiento';
    }

    // 11. Noticias & Información
    if (name.contains('24h') ||
        name.contains('24 horas') ||
        name.contains('noticia') ||
        name.contains('news') ||
        name.contains('bbc') ||
        name.contains('cnn') ||
        name.contains('euronews') ||
        name.contains('sky news') ||
        name.contains('al jazeera') ||
        rawCat.contains('news') ||
        rawCat.contains('noticias')) {
      return 'Noticias & Información';
    }

    // Si tiene categoría original útil que no sea genérica, respetarla con mayúscula inicial
    if (channel.category.trim().isNotEmpty &&
        !channel.category.toLowerCase().contains('general') &&
        !channel.category.toLowerCase().contains('spain') &&
        !channel.category.toLowerCase().contains('undefined')) {
      final trimmed = channel.category.trim();
      return trimmed[0].toUpperCase() + trimmed.substring(1);
    }

    return 'General';
  }

  /// Agrupa y ordena un mapa de canales según la jerarquía de categorías
  static Map<String, List<ChannelEntity>> groupAndSort(List<ChannelEntity> channels) {
    final Map<String, List<ChannelEntity>> grouped = {};

    for (final channel in channels) {
      final cat = categorize(channel);
      // Asignar el canal con su categoría enriquecida
      final enrichedChannel = channel.category == cat
          ? channel
          : channel.copyWith(category: cat);

      grouped.putIfAbsent(cat, () => []).add(enrichedChannel);
    }

    // Ordenar el mapa de resultado siguiendo strictly `orderedCategories`
    final Map<String, List<ChannelEntity>> sortedMap = {};
    for (final cat in orderedCategories) {
      if (grouped.containsKey(cat) && grouped[cat]!.isNotEmpty) {
        sortedMap[cat] = grouped[cat]!;
      }
    }

    // Añadir cualquier otra categoría no contemplada en la lista principal
    for (final entry in grouped.entries) {
      if (!sortedMap.containsKey(entry.key)) {
        sortedMap[entry.key] = entry.value;
      }
    }

    return sortedMap;
  }
}
