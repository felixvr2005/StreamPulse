import 'package:flutter/foundation.dart';

@immutable
class HttpCacheEntry {
  final String url;
  final String? etag;
  final String? lastModified;
  final dynamic data;
  final Map<String, List<String>> headers;
  final DateTime cachedAt;
  final int statusCode;

  const HttpCacheEntry({
    required this.url,
    this.etag,
    this.lastModified,
    required this.data,
    this.headers = const {},
    required this.cachedAt,
    this.statusCode = 200,
  });

  HttpCacheEntry copyWith({
    String? url,
    String? etag,
    String? lastModified,
    dynamic data,
    Map<String, List<String>>? headers,
    DateTime? cachedAt,
    int? statusCode,
  }) {
    return HttpCacheEntry(
      url: url ?? this.url,
      etag: etag ?? this.etag,
      lastModified: lastModified ?? this.lastModified,
      data: data ?? this.data,
      headers: headers ?? this.headers,
      cachedAt: cachedAt ?? this.cachedAt,
      statusCode: statusCode ?? this.statusCode,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HttpCacheEntry &&
          runtimeType == other.runtimeType &&
          url == other.url &&
          etag == other.etag &&
          lastModified == other.lastModified &&
          statusCode == other.statusCode;

  @override
  int get hashCode => Object.hash(url, etag, lastModified, statusCode);
}
