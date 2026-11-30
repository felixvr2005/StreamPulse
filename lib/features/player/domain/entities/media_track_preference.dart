import 'package:flutter/foundation.dart';

/// Entidad inmutable de dominio puro para las preferencias de pistas por medio.
@immutable
class MediaTrackPreference {
  final String mediaKey;
  final String? selectedAudioLanguage;
  final String? selectedAudioTitle;
  final String? selectedSubtitleLanguage;
  final String? selectedSubtitleTitle;
  final bool isSubtitleEnabled;
  final DateTime updatedAt;

  const MediaTrackPreference({
    required this.mediaKey,
    this.selectedAudioLanguage,
    this.selectedAudioTitle,
    this.selectedSubtitleLanguage,
    this.selectedSubtitleTitle,
    this.isSubtitleEnabled = true,
    required this.updatedAt,
  });

  MediaTrackPreference copyWith({
    String? mediaKey,
    String? selectedAudioLanguage,
    String? selectedAudioTitle,
    String? selectedSubtitleLanguage,
    String? selectedSubtitleTitle,
    bool? isSubtitleEnabled,
    DateTime? updatedAt,
  }) {
    return MediaTrackPreference(
      mediaKey: mediaKey ?? this.mediaKey,
      selectedAudioLanguage: selectedAudioLanguage ?? this.selectedAudioLanguage,
      selectedAudioTitle: selectedAudioTitle ?? this.selectedAudioTitle,
      selectedSubtitleLanguage: selectedSubtitleLanguage ?? this.selectedSubtitleLanguage,
      selectedSubtitleTitle: selectedSubtitleTitle ?? this.selectedSubtitleTitle,
      isSubtitleEnabled: isSubtitleEnabled ?? this.isSubtitleEnabled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaTrackPreference &&
          runtimeType == other.runtimeType &&
          mediaKey == other.mediaKey &&
          selectedAudioLanguage == other.selectedAudioLanguage &&
          selectedAudioTitle == other.selectedAudioTitle &&
          selectedSubtitleLanguage == other.selectedSubtitleLanguage &&
          selectedSubtitleTitle == other.selectedSubtitleTitle &&
          isSubtitleEnabled == other.isSubtitleEnabled &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
        mediaKey,
        selectedAudioLanguage,
        selectedAudioTitle,
        selectedSubtitleLanguage,
        selectedSubtitleTitle,
        isSubtitleEnabled,
        updatedAt,
      );
}
