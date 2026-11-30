import 'package:isar/isar.dart';
import '../../../domain/entities/epg_programme_entity.dart';
import '../../models/cached_epg_programme_model.dart';
import 'epg_local_data_source.dart';

class EpgIsarLocalDataSource implements EpgLocalDataSource {
  final Isar isar;
  static const int batchSize = 500;

  EpgIsarLocalDataSource({required this.isar});

  @override
  Future<List<EpgProgrammeEntity>> getCachedProgrammes(String sourceUrl) async {
    final models = await isar.cachedEpgProgrammeModels
        .filter()
        .sourceUrlEqualTo(sourceUrl)
        .findAll();

    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> saveProgrammes(
    List<EpgProgrammeEntity> programmes,
    String sourceUrl,
  ) async {
    await clearProgrammes(sourceUrl);

    final models = programmes
        .map((p) => CachedEpgProgrammeModel.fromEntity(p, sourceUrl))
        .toList();

    for (var i = 0; i < models.length; i += batchSize) {
      final end =
          (i + batchSize < models.length) ? i + batchSize : models.length;
      final chunk = models.sublist(i, end);

      await isar.writeTxn(() async {
        await isar.cachedEpgProgrammeModels.putAll(chunk);
      });
    }
  }

  @override
  Future<void> clearProgrammes(String sourceUrl) async {
    await isar.writeTxn(() async {
      await isar.cachedEpgProgrammeModels
          .filter()
          .sourceUrlEqualTo(sourceUrl)
          .deleteAll();
    });
  }
}
