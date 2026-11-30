import 'package:isar/isar.dart';

part 'watch_progress.g.dart';

@collection
class WatchProgress {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String streamUrl;

  @Index(composite: [CompositeIndex('updatedAt')])
  String? profileId;

  String? mediaId;

  int? audioTrackIndex;

  int? subtitleTrackIndex;

  String? activeServer;

  late String title;

  late int positionInSeconds;

  late int durationInSeconds;

  late DateTime updatedAt;
}
