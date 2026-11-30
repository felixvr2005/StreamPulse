import 'package:flutter/foundation.dart';
import 'channel_source.dart';
import 'epg_programme_entity.dart';

@immutable
class ChannelEntity {
  final String id;
  final String name;
  final String urlStream;
  final String? urlLogo;
  final String category;
  final String? epgId;
  final Map<String, String> httpHeaders;
  final EpgProgrammeEntity? currentProgramme;
  final EpgProgrammeEntity? nextProgramme;
  final List<ChannelSource> sources;

  const ChannelEntity({
    required this.id,
    required this.name,
    required this.urlStream,
    this.urlLogo,
    this.category = 'General',
    this.epgId,
    this.httpHeaders = const {},
    this.currentProgramme,
    this.nextProgramme,
    this.sources = const [],
  });

  ChannelEntity copyWith({
    String? id,
    String? name,
    String? urlStream,
    String? urlLogo,
    String? category,
    String? epgId,
    Map<String, String>? httpHeaders,
    EpgProgrammeEntity? currentProgramme,
    EpgProgrammeEntity? nextProgramme,
    List<ChannelSource>? sources,
  }) {
    return ChannelEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      urlStream: urlStream ?? this.urlStream,
      urlLogo: urlLogo ?? this.urlLogo,
      category: category ?? this.category,
      epgId: epgId ?? this.epgId,
      httpHeaders: httpHeaders ?? this.httpHeaders,
      currentProgramme: currentProgramme ?? this.currentProgramme,
      nextProgramme: nextProgramme ?? this.nextProgramme,
      sources: sources ?? this.sources,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'urlStream': urlStream,
      'urlLogo': urlLogo,
      'category': category,
      'epgId': epgId,
      'httpHeaders': httpHeaders,
      'currentProgramme': currentProgramme?.toJson(),
      'nextProgramme': nextProgramme?.toJson(),
      'sources': sources.map((s) => s.toJson()).toList(),
    };
  }

  factory ChannelEntity.fromJson(Map<String, dynamic> json) {
    return ChannelEntity(
      id: json['id'] as String,
      name: json['name'] as String,
      urlStream: json['urlStream'] as String,
      urlLogo: json['urlLogo'] as String?,
      category: json['category'] as String? ?? 'General',
      epgId: json['epgId'] as String?,
      httpHeaders: (json['httpHeaders'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v.toString()),
          ) ??
          const {},
      currentProgramme: json['currentProgramme'] != null
          ? EpgProgrammeEntity.fromJson(
              json['currentProgramme'] as Map<String, dynamic>)
          : null,
      nextProgramme: json['nextProgramme'] != null
          ? EpgProgrammeEntity.fromJson(
              json['nextProgramme'] as Map<String, dynamic>)
          : null,
      sources: (json['sources'] as List<dynamic>?)
              ?.map((s) => ChannelSource.fromJson(s as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChannelEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          urlStream == other.urlStream &&
          urlLogo == other.urlLogo &&
          category == other.category &&
          epgId == other.epgId &&
          mapEquals(httpHeaders, other.httpHeaders) &&
          listEquals(sources, other.sources);

  @override
  int get hashCode => Object.hash(
        id,
        name,
        urlStream,
        urlLogo,
        category,
        epgId,
        Object.hashAll(httpHeaders.entries),
        Object.hashAll(sources),
      );

  @override
  String toString() {
    return 'ChannelEntity(id: $id, name: $name, category: $category, sources: ${sources.length}, current: ${currentProgramme?.title})';
  }
}
