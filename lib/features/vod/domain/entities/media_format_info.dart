import 'package:flutter/foundation.dart';

/// Tipos de sello para selección de micro-bordes y estilos de color sutiles.
enum FormatBadgeType {
  resolution,
  dolbyVision,
  hdr,
  audio,
  codec,
  general,
}

/// Sello de resolución detectado en metadatos del medio.
enum ResolutionBadge {
  uhd4k(label: '4K', priority: 100, type: FormatBadgeType.resolution),
  p1080(label: '1080p', priority: 80, type: FormatBadgeType.resolution),
  p720(label: '720p', priority: 60, type: FormatBadgeType.resolution),
  sd(label: 'SD', priority: 40, type: FormatBadgeType.resolution);

  final String label;
  final int priority;
  final FormatBadgeType type;

  const ResolutionBadge({
    required this.label,
    required this.priority,
    required this.type,
  });

  /// Alias canónico para 4K UHD.
  static const ResolutionBadge r4k = ResolutionBadge.uhd4k;
}

/// Sello de tecnología de video y alto rango dinámico (HDR).
enum VideoTechBadge {
  dolbyVision(label: 'DV', priority: 95, type: FormatBadgeType.dolbyVision),
  hdr10Plus(label: 'HDR10+', priority: 90, type: FormatBadgeType.hdr),
  hdr10(label: 'HDR', priority: 85, type: FormatBadgeType.hdr),
  sdr(label: 'SDR', priority: 30, type: FormatBadgeType.general);

  final String label;
  final int priority;
  final FormatBadgeType type;

  const VideoTechBadge({
    required this.label,
    required this.priority,
    required this.type,
  });
}

/// Sello de formato acústico multicanal o audio espacial.
enum AudioTechBadge {
  dolbyAtmos(label: 'ATMOS', priority: 92, type: FormatBadgeType.audio),
  dtsX(label: 'DTS:X', priority: 88, type: FormatBadgeType.audio),
  surround71(label: '7.1', priority: 70, type: FormatBadgeType.audio),
  surround51(label: '5.1', priority: 65, type: FormatBadgeType.audio),
  stereo(label: 'STEREO', priority: 20, type: FormatBadgeType.general);

  final String label;
  final int priority;
  final FormatBadgeType type;

  const AudioTechBadge({
    required this.label,
    required this.priority,
    required this.type,
  });
}

/// Sello de códec de compresión de video.
enum VideoCodecBadge {
  av1(label: 'AV1', priority: 55, type: FormatBadgeType.codec),
  hevc(label: 'HEVC', priority: 50, type: FormatBadgeType.codec),
  h264(label: 'H.264', priority: 45, type: FormatBadgeType.codec);

  final String label;
  final int priority;
  final FormatBadgeType type;

  const VideoCodecBadge({
    required this.label,
    required this.priority,
    required this.type,
  });
}

/// Objeto de valor inmutable que encapsula las tecnologías y resolución de un medio.
@immutable
class MediaFormatInfo {
  final ResolutionBadge? resolution;
  final VideoTechBadge? videoTech;
  final AudioTechBadge? audioTech;
  final VideoCodecBadge? videoCodec;

  const MediaFormatInfo({
    this.resolution,
    this.videoTech,
    this.audioTech,
    this.videoCodec,
  });

  // Presets canónicos
  static const MediaFormatInfo empty = MediaFormatInfo();

  static const MediaFormatInfo uhd4k = MediaFormatInfo(
    resolution: ResolutionBadge.uhd4k,
  );

  static const MediaFormatInfo fhd1080p = MediaFormatInfo(
    resolution: ResolutionBadge.p1080,
  );

  static const MediaFormatInfo hd720p = MediaFormatInfo(
    resolution: ResolutionBadge.p720,
  );

  static const MediaFormatInfo uhd4kDolbyVision = MediaFormatInfo(
    resolution: ResolutionBadge.uhd4k,
    videoTech: VideoTechBadge.dolbyVision,
    audioTech: AudioTechBadge.dolbyAtmos,
  );

  static const MediaFormatInfo uhd4kHdr = MediaFormatInfo(
    resolution: ResolutionBadge.uhd4k,
    videoTech: VideoTechBadge.hdr10,
    audioTech: AudioTechBadge.surround51,
  );

  bool get isEmpty =>
      resolution == null &&
      videoTech == null &&
      audioTech == null &&
      videoCodec == null;

  bool get isNotEmpty => !isEmpty;
  bool get hasAnyBadge => isNotEmpty;

  /// Retorna las etiquetas priorizadas ordenadas por relevancia técnica descendente.
  List<String> prioritizedBadges({int maxBadges = 3}) {
    final items = <PrioritizedBadgeItem>[];

    if (resolution != null) {
      items.add(PrioritizedBadgeItem(resolution!.label, resolution!.priority, resolution!.type));
    }
    if (videoTech != null) {
      items.add(PrioritizedBadgeItem(videoTech!.label, videoTech!.priority, videoTech!.type));
    }
    if (audioTech != null) {
      items.add(PrioritizedBadgeItem(audioTech!.label, audioTech!.priority, audioTech!.type));
    }
    if (videoCodec != null) {
      items.add(PrioritizedBadgeItem(videoCodec!.label, videoCodec!.priority, videoCodec!.type));
    }

    items.sort((a, b) => b.priority.compareTo(a.priority));

    final count = items.length < maxBadges ? items.length : maxBadges;
    return items.sublist(0, count).map((item) => item.label).toList();
  }

  /// Retorna los items con tipo para renderizado enriquecido de micro-pills.
  List<PrioritizedBadgeItem> prioritizedBadgeItems({int maxBadges = 3}) {
    final items = <PrioritizedBadgeItem>[];

    if (resolution != null) {
      items.add(PrioritizedBadgeItem(resolution!.label, resolution!.priority, resolution!.type));
    }
    if (videoTech != null) {
      items.add(PrioritizedBadgeItem(videoTech!.label, videoTech!.priority, videoTech!.type));
    }
    if (audioTech != null) {
      items.add(PrioritizedBadgeItem(audioTech!.label, audioTech!.priority, audioTech!.type));
    }
    if (videoCodec != null) {
      items.add(PrioritizedBadgeItem(videoCodec!.label, videoCodec!.priority, videoCodec!.type));
    }

    items.sort((a, b) => b.priority.compareTo(a.priority));

    final count = items.length < maxBadges ? items.length : maxBadges;
    return items.sublist(0, count);
  }

  MediaFormatInfo copyWith({
    ResolutionBadge? resolution,
    bool clearResolution = false,
    VideoTechBadge? videoTech,
    bool clearVideoTech = false,
    AudioTechBadge? audioTech,
    bool clearAudioTech = false,
    VideoCodecBadge? videoCodec,
    bool clearVideoCodec = false,
  }) {
    return MediaFormatInfo(
      resolution: clearResolution ? null : (resolution ?? this.resolution),
      videoTech: clearVideoTech ? null : (videoTech ?? this.videoTech),
      audioTech: clearAudioTech ? null : (audioTech ?? this.audioTech),
      videoCodec: clearVideoCodec ? null : (videoCodec ?? this.videoCodec),
    );
  }

  Map<String, dynamic> toJson() => {
        if (resolution != null) 'resolution': resolution!.name,
        if (videoTech != null) 'videoTech': videoTech!.name,
        if (audioTech != null) 'audioTech': audioTech!.name,
        if (videoCodec != null) 'videoCodec': videoCodec!.name,
      };

  factory MediaFormatInfo.fromJson(Map<String, dynamic> json) {
    ResolutionBadge? resolution;
    VideoTechBadge? videoTech;
    AudioTechBadge? audioTech;
    VideoCodecBadge? videoCodec;

    final resStr = json['resolution'] as String?;
    if (resStr != null) {
      for (final r in ResolutionBadge.values) {
        if (r.name == resStr) {
          resolution = r;
          break;
        }
      }
    }

    final vidStr = json['videoTech'] as String?;
    if (vidStr != null) {
      for (final v in VideoTechBadge.values) {
        if (v.name == vidStr) {
          videoTech = v;
          break;
        }
      }
    }

    final audStr = json['audioTech'] as String?;
    if (audStr != null) {
      for (final a in AudioTechBadge.values) {
        if (a.name == audStr) {
          audioTech = a;
          break;
        }
      }
    }

    final codStr = json['videoCodec'] as String?;
    if (codStr != null) {
      for (final c in VideoCodecBadge.values) {
        if (c.name == codStr) {
          videoCodec = c;
          break;
        }
      }
    }

    return MediaFormatInfo(
      resolution: resolution,
      videoTech: videoTech,
      audioTech: audioTech,
      videoCodec: videoCodec,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaFormatInfo &&
          runtimeType == other.runtimeType &&
          resolution == other.resolution &&
          videoTech == other.videoTech &&
          audioTech == other.audioTech &&
          videoCodec == other.videoCodec;

  @override
  int get hashCode => Object.hash(resolution, videoTech, audioTech, videoCodec);
}

class PrioritizedBadgeItem {
  final String label;
  final int priority;
  final FormatBadgeType type;

  const PrioritizedBadgeItem(this.label, this.priority, this.type);
}
