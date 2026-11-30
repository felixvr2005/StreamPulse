import 'package:isar/isar.dart';

part 'cached_tmdb_metadata_model.g.dart';

/// Modelo Isar para almacenar en caché metadatos enriquecidos de TMDB con clave compuesta por idioma.
@collection
class CachedTmdbMetadataModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String compositeKey;

  @Index(composite: [CompositeIndex('languageCode')])
  String? tmdbId;

  late String query;

  late String languageCode;

  late String title;

  late String overview;

  String? posterUrl;

  String? backdropUrl;

  late double rating;

  int? releaseYear;

  late DateTime cachedAt;
}
