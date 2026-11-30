import 'package:isar/isar.dart';
import '../../domain/entities/channel_health_result.dart';

part 'channel_health_model.g.dart';

@collection
class ChannelHealthModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String streamUrl;

  @Index()
  late String channelId;

  @Enumerated(EnumType.name)
  @Index()
  late HealthStatus status;

  late int latencyMs;
  int? statusCode;

  @Index()
  late DateTime lastChecked;

  String? errorMessage;

  bool get isExpired {
    // Validez de caché de salud: 6 horas
    return DateTime.now().difference(lastChecked).inHours > 6;
  }
}
