import 'package:flutter/foundation.dart';
import '../../../../core/network/header_profile.dart';

@immutable
class ResolvedStreamInfo {
  final String originalUrl;
  final String resolvedUrl;
  final HeaderProfile headerProfile;
  final Map<String, String> headers;
  final int redirectHops;

  const ResolvedStreamInfo({
    required this.originalUrl,
    required this.resolvedUrl,
    required this.headerProfile,
    this.headers = const {},
    this.redirectHops = 0,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResolvedStreamInfo &&
          runtimeType == other.runtimeType &&
          originalUrl == other.originalUrl &&
          resolvedUrl == other.resolvedUrl &&
          headerProfile == other.headerProfile &&
          mapEquals(headers, other.headers) &&
          redirectHops == other.redirectHops;

  @override
  int get hashCode => Object.hash(
        originalUrl,
        resolvedUrl,
        headerProfile,
        Object.hashAll(headers.entries),
        redirectHops,
      );

  @override
  String toString() =>
      'ResolvedStreamInfo(original: $originalUrl, resolved: $resolvedUrl, profile: ${headerProfile.name}, hops: $redirectHops)';
}
