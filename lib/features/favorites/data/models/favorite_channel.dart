import 'package:isar/isar.dart';

part 'favorite_channel.g.dart';

@collection
class FavoriteChannel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String channelId;

  @Index(composite: [CompositeIndex('addedAt')])
  @Index(composite: [CompositeIndex('category')])
  String? profileId;

  late String name;

  String? logoUrl;

  String? category;

  late String streamUrl;

  late DateTime addedAt;
}
