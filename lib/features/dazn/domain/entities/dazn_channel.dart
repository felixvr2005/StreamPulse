import 'package:flutter/foundation.dart';
import 'dazn_category.dart';

@immutable
class DaznChannel {
  final String id;
  final String name;
  final String callsign;
  final String? logoUrl;
  final String? streamUrl;
  final DaznCategory? category;

  const DaznChannel({
    required this.id,
    required this.name,
    required this.callsign,
    this.logoUrl,
    this.streamUrl,
    this.category,
  });

  bool get is4K {
    final upperName = name.toUpperCase();
    final upperCallsign = callsign.toUpperCase();
    return upperName.contains('4K') ||
        upperName.contains('UHD') ||
        upperName.contains('2160') ||
        upperCallsign.contains('4K') ||
        upperCallsign.contains('UHD') ||
        upperCallsign.contains('2160');
  }

  DaznChannel copyWith({
    String? id,
    String? name,
    String? callsign,
    String? logoUrl,
    String? streamUrl,
    DaznCategory? category,
  }) {
    return DaznChannel(
      id: id ?? this.id,
      name: name ?? this.name,
      callsign: callsign ?? this.callsign,
      logoUrl: logoUrl ?? this.logoUrl,
      streamUrl: streamUrl ?? this.streamUrl,
      category: category ?? this.category,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DaznChannel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          callsign == other.callsign &&
          logoUrl == other.logoUrl &&
          streamUrl == other.streamUrl &&
          category == other.category;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        callsign,
        logoUrl,
        streamUrl,
        category,
      );
}
