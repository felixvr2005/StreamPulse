import 'package:flutter/foundation.dart';
import 'stream_quality.dart';

@immutable
class ChannelSource {
  final String url;
  final StreamQuality quality;
  final String? label;
  final Map<String, String> httpHeaders;

  const ChannelSource({
    required this.url,
    this.quality = StreamQuality.unknown,
    this.label,
    this.httpHeaders = const {},
  });

  ChannelSource copyWith({
    String? url,
    StreamQuality? quality,
    String? label,
    Map<String, String>? httpHeaders,
  }) {
    return ChannelSource(
      url: url ?? this.url,
      quality: quality ?? this.quality,
      label: label ?? this.label,
      httpHeaders: httpHeaders ?? this.httpHeaders,
    );
  }

  Map<String, dynamic> toJson() => {
        'url': url,
        'quality': quality.name,
        'label': label,
        'httpHeaders': httpHeaders,
      };

  factory ChannelSource.fromJson(Map<String, dynamic> json) => ChannelSource(
        url: json['url'] as String,
        quality: StreamQuality.values.firstWhere(
          (q) => q.name == json['quality'],
          orElse: () => StreamQuality.unknown,
        ),
        label: json['label'] as String?,
        httpHeaders: (json['httpHeaders'] as Map<String, dynamic>?)?.map(
              (k, v) => MapEntry(k, v.toString()),
            ) ??
            const {},
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChannelSource &&
          runtimeType == other.runtimeType &&
          url == other.url &&
          quality == other.quality &&
          label == other.label &&
          mapEquals(httpHeaders, other.httpHeaders);

  @override
  int get hashCode => Object.hash(
        url,
        quality,
        label,
        Object.hashAll(httpHeaders.entries),
      );

  @override
  String toString() =>
      'ChannelSource(url: $url, quality: ${quality.name}, label: $label)';
}
