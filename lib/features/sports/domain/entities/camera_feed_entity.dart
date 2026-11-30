import 'package:flutter/foundation.dart';
import '../../../player/domain/entities/stream_source.dart';

enum CameraAngleType {
  main,
  onboard,
  pitlane,
  timing,
  helicopter,
  driverTracker,
}

@immutable
class CameraFeedEntity {
  final String id;
  final String name;
  final CameraAngleType angleType;
  final StreamSource streamSource;
  final int? driverNumber;
  final String? driverName;
  final bool isAvailable;

  const CameraFeedEntity({
    required this.id,
    required this.name,
    required this.angleType,
    required this.streamSource,
    this.driverNumber,
    this.driverName,
    this.isAvailable = true,
  });

  bool get isMain => angleType == CameraAngleType.main;
  bool get hasDriver => driverNumber != null || (driverName != null && driverName!.isNotEmpty);

  CameraFeedEntity copyWith({
    String? id,
    String? name,
    CameraAngleType? angleType,
    StreamSource? streamSource,
    int? driverNumber,
    String? driverName,
    bool? isAvailable,
  }) {
    return CameraFeedEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      angleType: angleType ?? this.angleType,
      streamSource: streamSource ?? this.streamSource,
      driverNumber: driverNumber ?? this.driverNumber,
      driverName: driverName ?? this.driverName,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CameraFeedEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          angleType == other.angleType &&
          streamSource == other.streamSource &&
          driverNumber == other.driverNumber &&
          driverName == other.driverName &&
          isAvailable == other.isAvailable;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        angleType,
        streamSource,
        driverNumber,
        driverName,
        isAvailable,
      );
}
