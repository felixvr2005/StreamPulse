import 'dart:convert';
import 'package:isar/isar.dart';
import '../../domain/entities/channel_entity.dart';

part 'cached_channel_model.g.dart';

@collection
class CachedChannelModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String channelId;

  late String name;
  late String urlStream;
  String? urlLogo;

  @Index()
  late String category;

  @Index()
  String? epgId;

  late String httpHeadersJson;
  late int cachedAtEpochMs;

  @Index(composite: [CompositeIndex('category')])
  late String sourceUrl;

  ChannelEntity toEntity() {
    Map<String, String> headers = {};
    if (httpHeadersJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(httpHeadersJson) as Map<String, dynamic>;
        headers = decoded.map((k, v) => MapEntry(k, v.toString()));
      } catch (_) {}
    }

    return ChannelEntity(
      id: channelId,
      name: name,
      urlStream: urlStream,
      urlLogo: urlLogo,
      category: category,
      epgId: epgId,
      httpHeaders: headers,
    );
  }

  static CachedChannelModel fromEntity(ChannelEntity entity, String sourceUrl) {
    return CachedChannelModel()
      ..channelId = entity.id
      ..name = entity.name
      ..urlStream = entity.urlStream
      ..urlLogo = entity.urlLogo
      ..category = entity.category
      ..epgId = entity.epgId
      ..httpHeadersJson = jsonEncode(entity.httpHeaders)
      ..cachedAtEpochMs = DateTime.now().millisecondsSinceEpoch
      ..sourceUrl = sourceUrl;
  }
}
