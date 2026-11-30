import 'package:flutter/foundation.dart';
import '../../../player/domain/entities/stream_source.dart';
import 'sports_competition.dart';
import 'sports_event_status.dart';

enum MatchStatus { upcoming, live, finished }

@immutable
class MatchEntity {
  final String id;
  final String localTeam;
  final String awayTeam;
  final String? localBadgeUrl;
  final String? awayBadgeUrl;
  final String leagueName;
  final String? leagueFlagUrl;
  final DateTime startTime;
  final MatchStatus status;
  final String? score; // ej: "2 - 1"
  final int? homeScore;
  final int? awayScore;
  final List<StreamSource> broadcastLinks;
  final SportsCompetition? competition;
  final SportsEventStatus? eventStatus;
  final bool isFavorite;

  const MatchEntity({
    required this.id,
    required this.localTeam,
    required this.awayTeam,
    this.localBadgeUrl,
    this.awayBadgeUrl,
    required this.leagueName,
    this.leagueFlagUrl,
    required this.startTime,
    this.status = MatchStatus.upcoming,
    this.score,
    this.homeScore,
    this.awayScore,
    this.broadcastLinks = const [],
    this.competition,
    this.eventStatus,
    this.isFavorite = false,
  });

  bool get isLive => status == MatchStatus.live || (eventStatus?.isLive ?? false);

  String get formattedStartTime => formattedLocalStartTime;

  String get formattedLocalStartTime {
    final local = startTime.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String get formattedLocalDate {
    final local = startTime.toLocal();
    final year = local.year.toString();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  MatchEntity copyWith({
    String? id,
    String? localTeam,
    String? awayTeam,
    String? localBadgeUrl,
    String? awayBadgeUrl,
    String? leagueName,
    String? leagueFlagUrl,
    DateTime? startTime,
    MatchStatus? status,
    String? score,
    int? homeScore,
    int? awayScore,
    List<StreamSource>? broadcastLinks,
    SportsCompetition? competition,
    SportsEventStatus? eventStatus,
    bool? isFavorite,
  }) {
    return MatchEntity(
      id: id ?? this.id,
      localTeam: localTeam ?? this.localTeam,
      awayTeam: awayTeam ?? this.awayTeam,
      localBadgeUrl: localBadgeUrl ?? this.localBadgeUrl,
      awayBadgeUrl: awayBadgeUrl ?? this.awayBadgeUrl,
      leagueName: leagueName ?? this.leagueName,
      leagueFlagUrl: leagueFlagUrl ?? this.leagueFlagUrl,
      startTime: startTime ?? this.startTime,
      status: status ?? this.status,
      score: score ?? this.score,
      homeScore: homeScore ?? this.homeScore,
      awayScore: awayScore ?? this.awayScore,
      broadcastLinks: broadcastLinks ?? this.broadcastLinks,
      competition: competition ?? this.competition,
      eventStatus: eventStatus ?? this.eventStatus,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          localTeam == other.localTeam &&
          awayTeam == other.awayTeam &&
          leagueName == other.leagueName &&
          startTime == other.startTime &&
          status == other.status &&
          score == other.score &&
          homeScore == other.homeScore &&
          awayScore == other.awayScore &&
          competition == other.competition &&
          eventStatus == other.eventStatus &&
          isFavorite == other.isFavorite &&
          listEquals(broadcastLinks, other.broadcastLinks);

  @override
  int get hashCode => Object.hash(
        id,
        localTeam,
        awayTeam,
        leagueName,
        startTime,
        status,
        score,
        homeScore,
        awayScore,
        competition,
        eventStatus,
        isFavorite,
      );
}
