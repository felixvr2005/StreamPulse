import '../../../../core/network/header_profile.dart';

class StreamSource {
  final String label;
  final String url;
  final HeaderProfile headerProfile;

  const StreamSource({
    required this.label,
    required this.url,
    this.headerProfile = HeaderProfile.standard,
  });

  StreamSource copyWith({
    String? label,
    String? url,
    HeaderProfile? headerProfile,
  }) {
    return StreamSource(
      label: label ?? this.label,
      url: url ?? this.url,
      headerProfile: headerProfile ?? this.headerProfile,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StreamSource &&
          runtimeType == other.runtimeType &&
          label == other.label &&
          url == other.url &&
          headerProfile == other.headerProfile;

  @override
  int get hashCode => Object.hash(label, url, headerProfile);
}
