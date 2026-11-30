import 'package:flutter/foundation.dart';
import '../../../domain/entities/channel_entity.dart';
import '../../../domain/entities/epg_programme_entity.dart';
import 'chunked_m3u_parser.dart';
import 'chunked_xmltv_parser.dart';

class IptvIsolateRunner {
  /// Parsea una lista M3U de texto en un Isolate secundario
  static Future<List<ChannelEntity>> parseM3u(
    String content, {
    int chunkSize = 500,
  }) async {
    return compute(
      _runM3uParse,
      _M3uParseParams(content: content, chunkSize: chunkSize),
    );
  }

  /// Descomprime (si aplica GZIP) y parsea bytes M3U en un Isolate secundario
  static Future<List<ChannelEntity>> parseM3uBytes(
    List<int> bytes, {
    int chunkSize = 500,
  }) async {
    return compute(
      _runM3uBytesParse,
      _M3uBytesParseParams(bytes: bytes, chunkSize: chunkSize),
    );
  }

  /// Parsea texto XMLTV en un Isolate secundario
  static Future<List<EpgProgrammeEntity>> parseXmltv(
    String xmlContent, {
    int chunkSize = 500,
  }) async {
    return compute(
      _runXmltvParse,
      _XmltvParseParams(xmlContent: xmlContent, chunkSize: chunkSize),
    );
  }

  /// Descomprime (si aplica GZIP) y parsea bytes XMLTV en un Isolate secundario
  static Future<List<EpgProgrammeEntity>> parseXmltvBytes(
    List<int> bytes, {
    int chunkSize = 500,
  }) async {
    return compute(
      _runXmltvBytesParse,
      _XmltvBytesParseParams(bytes: bytes, chunkSize: chunkSize),
    );
  }

  static List<ChannelEntity> _runM3uParse(_M3uParseParams params) {
    return ChunkedM3uParser.parse(
      params.content,
      chunkSize: params.chunkSize,
    );
  }

  static List<ChannelEntity> _runM3uBytesParse(_M3uBytesParseParams params) {
    return ChunkedM3uParser.parseBytes(
      params.bytes,
      chunkSize: params.chunkSize,
    );
  }

  static List<EpgProgrammeEntity> _runXmltvParse(_XmltvParseParams params) {
    return ChunkedXmltvParser.parse(
      params.xmlContent,
      chunkSize: params.chunkSize,
    );
  }

  static List<EpgProgrammeEntity> _runXmltvBytesParse(
    _XmltvBytesParseParams params,
  ) {
    return ChunkedXmltvParser.parseBytes(
      params.bytes,
      chunkSize: params.chunkSize,
    );
  }
}

class _M3uParseParams {
  final String content;
  final int chunkSize;
  const _M3uParseParams({required this.content, required this.chunkSize});
}

class _M3uBytesParseParams {
  final List<int> bytes;
  final int chunkSize;
  const _M3uBytesParseParams({required this.bytes, required this.chunkSize});
}

class _XmltvParseParams {
  final String xmlContent;
  final int chunkSize;
  const _XmltvParseParams({required this.xmlContent, required this.chunkSize});
}

class _XmltvBytesParseParams {
  final List<int> bytes;
  final int chunkSize;
  const _XmltvBytesParseParams({
    required this.bytes,
    required this.chunkSize,
  });
}
