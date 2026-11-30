import '../../../domain/entities/epg_programme_entity.dart';

abstract class EpgLocalDataSource {
  Future<List<EpgProgrammeEntity>> getCachedProgrammes(String sourceUrl);
  Future<void> saveProgrammes(
    List<EpgProgrammeEntity> programmes,
    String sourceUrl,
  );
  Future<void> clearProgrammes(String sourceUrl);
}
