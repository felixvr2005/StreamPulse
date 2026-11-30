import 'package:isar/isar.dart';

part 'user_profile.g.dart';

@collection
class UserProfile {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String profileId;

  late String name;

  late int avatarColor;

  String? avatarUrl;

  late bool isKidsMode;

  late DateTime createdAt;
}
