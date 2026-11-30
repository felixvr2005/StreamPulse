import 'package:isar/isar.dart';
import '../../domain/entities/epg_programme_entity.dart';

part 'cached_epg_programme_model.g.dart';

@collection
class CachedEpgProgrammeModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String channelId;

  late String title;
  String? description;

  @Index()
  late DateTime start;

  @Index()
  late DateTime stop;

  String? category;
  String? iconUrl;
  late int cachedAtEpochMs;
  late String sourceUrl;

  EpgProgrammeEntity toEntity() {
    return EpgProgrammeEntity(
      channelId: channelId,
      title: title,
      description: description,
      start: start,
      stop: stop,
      category: category,
      iconUrl: iconUrl,
    );
  }

  static CachedEpgProgrammeModel fromEntity(
    EpgProgrammeEntity entity,
    String sourceUrl,
  ) {
    return CachedEpgProgrammeModel()
      ..channelId = entity.channelId
      ..title = entity.title
      ..description = entity.description
      ..start = entity.start
      ..stop = entity.stop
      ..category = entity.category
      ..iconUrl = entity.iconUrl
      ..cachedAtEpochMs = DateTime.now().millisecondsSinceEpoch
      ..sourceUrl = sourceUrl;
  }
}
