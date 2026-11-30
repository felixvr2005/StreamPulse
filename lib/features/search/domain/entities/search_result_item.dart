import 'package:flutter/foundation.dart';
import '../../../iptv/domain/entities/channel_entity.dart';
import '../../../iptv/domain/entities/epg_programme_entity.dart';
import '../../../sports/domain/entities/match_entity.dart';
import '../../../vod/domain/entities/media_entity.dart';

enum SearchResultType { channel, vod, epg, sports }

@immutable
class SearchResultItem {
  final String id;
  final String title;
  final String subtitle;
  final String? imageUrl;
  final SearchResultType type;
  final ChannelEntity? channel;
  final MediaEntity? media;
  final EpgProgrammeEntity? epgProgramme;
  final MatchEntity? match;
  final double score;

  SearchResultItem.channel(ChannelEntity ch, {this.score = 0.0})
      : id = 'channel_${ch.id}',
        title = ch.name,
        subtitle = ch.currentProgramme != null
            ? '🔴 ${ch.currentProgramme!.title}'
            : ch.category,
        imageUrl = ch.urlLogo,
        type = SearchResultType.channel,
        channel = ch,
        media = null,
        epgProgramme = null,
        match = null;

  SearchResultItem.vod(MediaEntity m, {this.score = 0.0})
      : id = 'vod_${m.id}',
        title = m.title,
        subtitle = '${m.platform.label} • ${m.genre} • ${m.releaseYear ?? ""}',
        imageUrl = m.posterUrl,
        type = SearchResultType.vod,
        channel = null,
        media = m,
        epgProgramme = null,
        match = null;

  SearchResultItem.epg(EpgProgrammeEntity prog, {ChannelEntity? linkedChannel, this.score = 0.0})
      : id = 'epg_${prog.channelId}_${prog.start.millisecondsSinceEpoch}',
        title = prog.title,
        subtitle = linkedChannel != null
            ? '${linkedChannel.name} • ${prog.category ?? "Guía TV"}'
            : (prog.category ?? 'Guía TV'),
        imageUrl = linkedChannel?.urlLogo ?? prog.iconUrl,
        type = SearchResultType.epg,
        channel = linkedChannel,
        media = null,
        epgProgramme = prog,
        match = null;

  SearchResultItem.sports(MatchEntity m, {this.score = 0.0})
      : id = 'sports_${m.id}',
        title = '${m.localTeam} vs ${m.awayTeam}',
        subtitle = '${m.leagueName} • ${m.isLive ? "🔴 EN VIVO" : m.formattedStartTime}',
        imageUrl = m.localBadgeUrl ?? m.leagueFlagUrl,
        type = SearchResultType.sports,
        channel = null,
        media = null,
        epgProgramme = null,
        match = m;

  const SearchResultItem({
    required this.id,
    required this.title,
    required this.subtitle,
    this.imageUrl,
    required this.type,
    this.channel,
    this.media,
    this.epgProgramme,
    this.match,
    this.score = 0.0,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchResultItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          type == other.type;

  @override
  int get hashCode => id.hashCode ^ type.hashCode;
}
