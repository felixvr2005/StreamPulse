import 'package:isar/isar.dart';
import '../../../domain/entities/channel_entity.dart';
import '../../models/cached_channel_model.dart';
import 'iptv_local_data_source.dart';

class IptvIsarLocalDataSource implements IptvLocalDataSource {
  final Isar isar;
  static const int batchSize = 500;

  IptvIsarLocalDataSource({required this.isar});

  @override
  Future<List<ChannelEntity>> getCachedChannels(String sourceUrl) async {
    final models = await isar.cachedChannelModels
        .filter()
        .sourceUrlEqualTo(sourceUrl)
        .findAll();

    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> saveChannels(
    List<ChannelEntity> channels,
    String sourceUrl,
  ) async {
    await clearChannels(sourceUrl);

    final models = channels
        .map((c) => CachedChannelModel.fromEntity(c, sourceUrl))
        .toList();

    for (var i = 0; i < models.length; i += batchSize) {
      final end =
          (i + batchSize < models.length) ? i + batchSize : models.length;
      final chunk = models.sublist(i, end);

      await isar.writeTxn(() async {
        await isar.cachedChannelModels.putAll(chunk);
      });
    }
  }

  @override
  Future<void> clearChannels(String sourceUrl) async {
    await isar.writeTxn(() async {
      await isar.cachedChannelModels
          .filter()
          .sourceUrlEqualTo(sourceUrl)
          .deleteAll();
    });
  }
}
