import '../../../domain/entities/channel_entity.dart';
import '../../../domain/services/channel_logo_resolver.dart';
import 'gzip_archive_helper.dart';

class ChunkedM3uParser {
  static final RegExp _tvgIdRegex =
      RegExp(r'''tvg-id\s*=\s*["']?([^"'\s,]+)["']?''', caseSensitive: false);
  static final RegExp _tvgNameRegex =
      RegExp(r'''tvg-name\s*=\s*["']([^"']+)["']''', caseSensitive: false);
  static final RegExp _tvgLogoRegex =
      RegExp(r'''tvg-logo\s*=\s*["']?([^"'\s,]+)["']?''', caseSensitive: false);
  static final RegExp _groupTitleRegex = RegExp(
      r'''(?:group-title|tvg-group)\s*=\s*["']([^"']+)["']''',
      caseSensitive: false);
  static final RegExp _unquotedGroupRegex = RegExp(
      r'''(?:group-title|tvg-group)\s*=\s*([^\s,]+)''',
      caseSensitive: false);

  /// Parsea texto M3U en lotes de tamaño [chunkSize] (por defecto 500)
  static List<ChannelEntity> parse(
    String content, {
    int chunkSize = 500,
    void Function(List<ChannelEntity> chunk)? onChunk,
  }) {
    if (content.isEmpty) return [];

    final lines = content.split(RegExp(r'\r?\n'));
    final state = _M3uParseState(chunkSize: chunkSize, onChunk: onChunk);

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isNotEmpty) {
        state.processLine(line);
      }
    }

    state.flush();
    return state.allChannels;
  }

  /// Descomprime bytes (si es GZIP) y parsea en chunks
  static List<ChannelEntity> parseBytes(
    List<int> bytes, {
    int chunkSize = 500,
    void Function(List<ChannelEntity> chunk)? onChunk,
  }) {
    final text = GzipArchiveHelper.decodeToString(bytes);
    return parse(text, chunkSize: chunkSize, onChunk: onChunk);
  }

  static ChannelEntity _buildChannel({
    required String extInfLine,
    required String streamUrl,
    required String? extGrp,
    required int index,
    required Map<String, String> headers,
  }) {
    final channelName = _extractChannelName(extInfLine, index);
    final rawLogo = _extractAttribute(extInfLine, _tvgLogoRegex);
    final logoUrl = ChannelLogoResolver.resolveLogoUrl(
      channelName: channelName,
      rawUrl: rawLogo,
    );
    final category = _extractCategory(extInfLine, extGrp);
    final epgId = _extractAttribute(extInfLine, _tvgIdRegex);

    final id = (epgId != null && epgId.isNotEmpty)
        ? '$epgId-$index'
        : 'channel-$index';

    return ChannelEntity(
      id: id,
      name: channelName,
      urlStream: streamUrl,
      urlLogo: logoUrl,
      category: category,
      epgId: epgId,
      httpHeaders: headers,
    );
  }

  static String _extractChannelName(String extInfLine, int index) {
    final commaIndex = extInfLine.lastIndexOf(',');
    if (commaIndex != -1 && commaIndex < extInfLine.length - 1) {
      final name = extInfLine.substring(commaIndex + 1).trim();
      if (name.isNotEmpty) return name;
    }
    final nameMatch = _tvgNameRegex.firstMatch(extInfLine);
    if (nameMatch != null) {
      final name = nameMatch.group(1)?.trim();
      if (name != null && name.isNotEmpty) return name;
    }
    return 'Canal $index';
  }

  static String _extractCategory(String extInfLine, String? extGrp) {
    if (extGrp != null && extGrp.trim().isNotEmpty) {
      return extGrp.trim();
    }
    final match = _groupTitleRegex.firstMatch(extInfLine) ??
        _unquotedGroupRegex.firstMatch(extInfLine);
    if (match != null) {
      final group = match.group(1)?.trim();
      if (group != null && group.isNotEmpty) return group;
    }
    return 'General';
  }

  static String? _extractAttribute(String line, RegExp regex) {
    final match = regex.firstMatch(line);
    return match?.group(1)?.trim();
  }
}

class _M3uParseState {
  String? extInf;
  String? group;
  Map<String, String> headers = {};
  int counter = 0;
  List<ChannelEntity> batch = [];
  final List<ChannelEntity> allChannels = [];
  final int chunkSize;
  final void Function(List<ChannelEntity> chunk)? onChunk;

  _M3uParseState({required this.chunkSize, this.onChunk});

  void processLine(String line) {
    if (line.startsWith('#EXTINF:')) {
      extInf = line;
      group = null;
      headers = {};
    } else if (line.startsWith('#EXTGRP:')) {
      group = line.substring(8).trim();
    } else if (line.startsWith('#EXTVLCOPT:http-user-agent=')) {
      headers['User-Agent'] = line.substring(27).trim();
    } else if (line.startsWith('#EXTVLCOPT:http-referrer=')) {
      headers['Referer'] = line.substring(25).trim();
    } else if (!line.startsWith('#') && extInf != null) {
      _emitChannel(line);
    }
  }

  void _emitChannel(String streamUrl) {
    counter++;
    final channel = ChunkedM3uParser._buildChannel(
      extInfLine: extInf!,
      streamUrl: streamUrl,
      extGrp: group,
      index: counter,
      headers: headers,
    );
    allChannels.add(channel);
    batch.add(channel);

    if (batch.length >= chunkSize) {
      onChunk?.call(List.unmodifiable(batch));
      batch = [];
    }
    extInf = null;
  }

  void flush() {
    if (batch.isNotEmpty) {
      onChunk?.call(List.unmodifiable(batch));
    }
  }
}
