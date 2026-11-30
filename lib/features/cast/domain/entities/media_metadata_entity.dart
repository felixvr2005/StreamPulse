/// Metadatos inmutables del contenido audiovisual proyectado hacia la pantalla receptora.
class MediaMetadataEntity {
  final String url;
  final String title;
  final String? posterUrl;
  final Duration startPosition;
  final String? subtitleUrl;
  final String contentType;
  final Map<String, String> headers;

  const MediaMetadataEntity({
    required this.url,
    required this.title,
    this.posterUrl,
    this.startPosition = Duration.zero,
    this.subtitleUrl,
    this.contentType = 'application/x-mpegURL',
    this.headers = const {},
  });

  bool get isHls =>
      url.contains('.m3u8') || contentType.toLowerCase().contains('mpegurl');

  MediaMetadataEntity copyWith({
    String? url,
    String? title,
    String? posterUrl,
    Duration? startPosition,
    String? subtitleUrl,
    String? contentType,
    Map<String, String>? headers,
  }) {
    return MediaMetadataEntity(
      url: url ?? this.url,
      title: title ?? this.title,
      posterUrl: posterUrl ?? this.posterUrl,
      startPosition: startPosition ?? this.startPosition,
      subtitleUrl: subtitleUrl ?? this.subtitleUrl,
      contentType: contentType ?? this.contentType,
      headers: headers ?? this.headers,
    );
  }

  Map<String, dynamic> toJson() => {
        'url': url,
        'title': title,
        'posterUrl': posterUrl,
        'startPositionMs': startPosition.inMilliseconds,
        'subtitleUrl': subtitleUrl,
        'contentType': contentType,
        'headers': headers,
      };

  factory MediaMetadataEntity.fromJson(Map<String, dynamic> json) {
    return MediaMetadataEntity(
      url: json['url'] as String? ?? '',
      title: json['title'] as String? ?? 'Desconocido',
      posterUrl: json['posterUrl'] as String?,
      startPosition: Duration(milliseconds: (json['startPositionMs'] as num?)?.toInt() ?? 0),
      subtitleUrl: json['subtitleUrl'] as String?,
      contentType: json['contentType'] as String? ?? 'application/x-mpegURL',
      headers: (json['headers'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v.toString()),
          ) ??
          const {},
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaMetadataEntity &&
          url == other.url &&
          title == other.title &&
          posterUrl == other.posterUrl &&
          startPosition == other.startPosition;

  @override
  int get hashCode => Object.hash(url, title, posterUrl, startPosition);

  @override
  String toString() => 'MediaMetadataEntity(title: $title, url: $url)';
}
