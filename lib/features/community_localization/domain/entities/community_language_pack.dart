import 'package:flutter/foundation.dart';

@immutable
class CommunityLanguagePack {
  final String id;
  final String languageCode;
  final String languageName;
  final String nativeName;
  final String flagEmoji;
  final String version;
  final DateTime lastUpdated;
  final String downloadUrl;
  final String authorOrCommunity;
  final double completionPercentage;
  final bool isInstalled;
  final bool isBuiltIn;
  final int byteSize;
  final String checksumSha256;
  final String fileFormat;

  const CommunityLanguagePack({
    required this.id,
    required this.languageCode,
    required this.languageName,
    required this.nativeName,
    required this.flagEmoji,
    required this.version,
    required this.lastUpdated,
    required this.downloadUrl,
    required this.authorOrCommunity,
    required this.completionPercentage,
    required this.isInstalled,
    required this.isBuiltIn,
    required this.byteSize,
    required this.checksumSha256,
    required this.fileFormat,
  });

  String get formattedSize {
    if (byteSize <= 0) return '0 B';
    if (byteSize < 1024) return '$byteSize B';
    if (byteSize < 1024 * 1024) {
      final kb = byteSize / 1024;
      return '${kb.toStringAsFixed(1)} KB';
    }
    final mb = byteSize / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  String get formattedCompletion {
    if (completionPercentage >= 99.95) return '100%';
    if (completionPercentage <= 0.0) return '0%';
    final formatted = completionPercentage.toStringAsFixed(1);
    if (formatted.endsWith('.0')) {
      return '${completionPercentage.toInt()}%';
    }
    return '$formatted%';
  }

  CommunityLanguagePack copyWith({
    String? id,
    String? languageCode,
    String? languageName,
    String? nativeName,
    String? flagEmoji,
    String? version,
    DateTime? lastUpdated,
    String? downloadUrl,
    String? authorOrCommunity,
    double? completionPercentage,
    bool? isInstalled,
    bool? isBuiltIn,
    int? byteSize,
    String? checksumSha256,
    String? fileFormat,
  }) {
    return CommunityLanguagePack(
      id: id ?? this.id,
      languageCode: languageCode ?? this.languageCode,
      languageName: languageName ?? this.languageName,
      nativeName: nativeName ?? this.nativeName,
      flagEmoji: flagEmoji ?? this.flagEmoji,
      version: version ?? this.version,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      authorOrCommunity: authorOrCommunity ?? this.authorOrCommunity,
      completionPercentage: completionPercentage ?? this.completionPercentage,
      isInstalled: isInstalled ?? this.isInstalled,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      byteSize: byteSize ?? this.byteSize,
      checksumSha256: checksumSha256 ?? this.checksumSha256,
      fileFormat: fileFormat ?? this.fileFormat,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'languageCode': languageCode,
      'languageName': languageName,
      'nativeName': nativeName,
      'flagEmoji': flagEmoji,
      'version': version,
      'lastUpdated': lastUpdated.toIso8601String(),
      'downloadUrl': downloadUrl,
      'authorOrCommunity': authorOrCommunity,
      'completionPercentage': completionPercentage,
      'isInstalled': isInstalled,
      'isBuiltIn': isBuiltIn,
      'byteSize': byteSize,
      'checksumSha256': checksumSha256,
      'fileFormat': fileFormat,
    };
  }

  factory CommunityLanguagePack.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    final dateVal = json['lastUpdated'];
    if (dateVal is DateTime) {
      parsedDate = dateVal;
    } else if (dateVal is String) {
      parsedDate = DateTime.tryParse(dateVal) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    final rawPercentage = json['completionPercentage'];
    final double percent = rawPercentage is num ? rawPercentage.toDouble() : 0.0;

    return CommunityLanguagePack(
      id: (json['id'] as String?) ?? '',
      languageCode: (json['languageCode'] as String?) ?? '',
      languageName: (json['languageName'] as String?) ?? '',
      nativeName: (json['nativeName'] as String?) ?? '',
      flagEmoji: (json['flagEmoji'] as String?) ?? '🌐',
      version: (json['version'] as String?) ?? '1.0.0',
      lastUpdated: parsedDate,
      downloadUrl: (json['downloadUrl'] as String?) ?? '',
      authorOrCommunity: (json['authorOrCommunity'] as String?) ?? '',
      completionPercentage: percent,
      isInstalled: (json['isInstalled'] as bool?) ?? false,
      isBuiltIn: (json['isBuiltIn'] as bool?) ?? false,
      byteSize: (json['byteSize'] as num?)?.toInt() ?? 0,
      checksumSha256: (json['checksumSha256'] as String?) ?? '',
      fileFormat: (json['fileFormat'] as String?) ?? 'json',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommunityLanguagePack &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          version == other.version &&
          isInstalled == other.isInstalled &&
          completionPercentage == other.completionPercentage;

  @override
  int get hashCode => id.hashCode ^ version.hashCode ^ isInstalled.hashCode;
}
