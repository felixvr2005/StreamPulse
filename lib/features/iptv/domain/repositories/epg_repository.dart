import '../entities/epg_programme_entity.dart';

abstract class EpgRepository {
  /// Descarga y parsea una guía XMLTV remota (soporta .xml.gz y caché 304)
  Future<List<EpgProgrammeEntity>> loadEpgFromUrl(
    String url, {
    bool forceRefresh = false,
  });

  /// Lee y parsea una guía XMLTV local (soporta .gz)
  Future<List<EpgProgrammeEntity>> loadEpgFromFile(String filePath);

  /// Parsea directamente texto XML
  List<EpgProgrammeEntity> parseContent(String content);

  /// Agrupa programas por ID de canal ordenados cronológicamente
  Map<String, List<EpgProgrammeEntity>> groupByChannel(
    List<EpgProgrammeEntity> programmes,
  );
}
