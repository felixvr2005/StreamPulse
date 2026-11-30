import 'dart:io';
import 'package:dio/dio.dart';

import '../../domain/entities/epg_programme_entity.dart';
import '../../domain/repositories/epg_repository.dart';
import '../datasources/local/epg_local_data_source.dart';
import '../datasources/parsers/chunked_xmltv_parser.dart';
import '../datasources/parsers/gzip_archive_helper.dart';
import '../datasources/parsers/iptv_isolate_runner.dart';

class EpgRepositoryImpl implements EpgRepository {
  final Dio dio;
  final EpgLocalDataSource? localDataSource;

  EpgRepositoryImpl({
    required this.dio,
    this.localDataSource,
  });

  @override
  Future<List<EpgProgrammeEntity>> loadEpgFromUrl(
    String url, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && localDataSource != null) {
      final cached = await localDataSource!.getCachedProgrammes(url);
      if (cached.isNotEmpty) return cached;
    }

    try {
      final response = await _fetchRemoteEpg(url, forceRefresh);
      return await _processRemoteResponse(response, url);
    } on DioException catch (e) {
      return await _handleDioException(e, url);
    } catch (e) {
      throw Exception('Fallo inesperado al procesar EPG: $e');
    }
  }

  Future<Response<dynamic>> _fetchRemoteEpg(
    String url,
    bool forceRefresh,
  ) async {
    final extra = {if (forceRefresh) 'bypass_cache': true};
    final headers = {'Accept': 'application/xml, text/xml, */*'};

    final uriPath = Uri.tryParse(url)?.path.toLowerCase() ?? '';
    if (uriPath.endsWith('.gz') || url.toLowerCase().endsWith('.gz')) {
      return await dio.get<List<int>>(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          headers: headers,
          extra: extra,
        ),
      );
    }

    try {
      return await dio.get<String>(
        url,
        options: Options(
          responseType: ResponseType.plain,
          headers: headers,
          extra: extra,
        ),
      );
    } on DioException {
      rethrow;
    } catch (_) {
      return await dio.get<dynamic>(
        url,
        options: Options(headers: headers, extra: extra),
      );
    }
  }

  Future<List<EpgProgrammeEntity>> _processRemoteResponse(
    Response<dynamic> response,
    String url,
  ) async {
    if (response.extra['from_cache'] == true && localDataSource != null) {
      final cached = await localDataSource!.getCachedProgrammes(url);
      if (cached.isNotEmpty) return cached;
    }

    final data = response.data;
    List<EpgProgrammeEntity> programmes = [];

    if (data is List<int>) {
      programmes = await IptvIsolateRunner.parseXmltvBytes(data);
    } else if (data is String) {
      final codeUnits = data.codeUnits;
      if (GzipArchiveHelper.isGzip(codeUnits)) {
        programmes = await IptvIsolateRunner.parseXmltvBytes(codeUnits);
      } else {
        programmes = await IptvIsolateRunner.parseXmltv(data);
      }
    }

    if (programmes.isNotEmpty && localDataSource != null) {
      await localDataSource!.saveProgrammes(programmes, url);
    }
    return programmes;
  }

  Future<List<EpgProgrammeEntity>> _handleDioException(
    DioException e,
    String url,
  ) async {
    if (localDataSource != null) {
      final cached = await localDataSource!.getCachedProgrammes(url);
      if (cached.isNotEmpty) return cached;
    }
    throw Exception('Error descargando EPG XMLTV: ${e.message}');
  }

  @override
  Future<List<EpgProgrammeEntity>> loadEpgFromFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('El archivo EPG no existe: $filePath');
      }

      final bytes = await file.readAsBytes();
      return await IptvIsolateRunner.parseXmltvBytes(bytes);
    } catch (e) {
      throw Exception('Error leyendo archivo EPG local: $e');
    }
  }

  @override
  List<EpgProgrammeEntity> parseContent(String content) {
    return ChunkedXmltvParser.parse(content);
  }

  @override
  Map<String, List<EpgProgrammeEntity>> groupByChannel(
    List<EpgProgrammeEntity> programmes,
  ) {
    final Map<String, List<EpgProgrammeEntity>> map = {};
    for (final prog in programmes) {
      map.putIfAbsent(prog.channelId, () => []).add(prog);
    }
    for (final list in map.values) {
      list.sort((a, b) => a.start.compareTo(b.start));
    }
    return map;
  }
}
