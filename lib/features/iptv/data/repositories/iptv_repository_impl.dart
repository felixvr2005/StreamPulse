import 'dart:io';
import 'package:dio/dio.dart';

import '../../domain/entities/channel_entity.dart';
import '../../domain/repositories/iptv_repository.dart';
import '../datasources/local/iptv_local_data_source.dart';
import '../datasources/parsers/chunked_m3u_parser.dart';
import '../datasources/parsers/gzip_archive_helper.dart';
import '../datasources/parsers/iptv_isolate_runner.dart';

class IptvRepositoryImpl implements IptvRepository {
  final Dio dio;
  final IptvLocalDataSource? localDataSource;

  IptvRepositoryImpl({
    required this.dio,
    this.localDataSource,
  });

  @override
  Future<List<ChannelEntity>> loadFromUrl(
    String url, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && localDataSource != null) {
      final cached = await localDataSource!.getCachedChannels(url);
      if (cached.isNotEmpty) return cached;
    }

    try {
      final response = await _fetchRemotePlaylist(url, forceRefresh);
      return await _processRemoteResponse(response, url);
    } on DioException catch (e) {
      return await _handleDioException(e, url);
    } catch (e) {
      throw Exception('Fallo inesperado al procesar lista remota: $e');
    }
  }

  Future<Response<dynamic>> _fetchRemotePlaylist(
    String url,
    bool forceRefresh,
  ) async {
    final extra = {if (forceRefresh) 'bypass_cache': true};

    final uriPath = Uri.tryParse(url)?.path.toLowerCase() ?? '';
    if (uriPath.endsWith('.gz') || url.toLowerCase().endsWith('.gz')) {
      return await dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes, extra: extra),
      );
    }

    try {
      return await dio.get<String>(
        url,
        options: Options(responseType: ResponseType.plain, extra: extra),
      );
    } on DioException {
      rethrow;
    } catch (_) {
      return await dio.get<dynamic>(
        url,
        options: Options(extra: extra),
      );
    }
  }

  Future<List<ChannelEntity>> _processRemoteResponse(
    Response<dynamic> response,
    String url,
  ) async {
    if (response.extra['from_cache'] == true && localDataSource != null) {
      final cached = await localDataSource!.getCachedChannels(url);
      if (cached.isNotEmpty) return cached;
    }

    final data = response.data;
    List<ChannelEntity> channels = [];

    if (data is List<int>) {
      channels = await IptvIsolateRunner.parseM3uBytes(data);
    } else if (data is String) {
      final codeUnits = data.codeUnits;
      if (GzipArchiveHelper.isGzip(codeUnits)) {
        channels = await IptvIsolateRunner.parseM3uBytes(codeUnits);
      } else {
        channels = await IptvIsolateRunner.parseM3u(data);
      }
    }

    if (channels.isNotEmpty && localDataSource != null) {
      await localDataSource!.saveChannels(channels, url);
    }
    return channels;
  }

  Future<List<ChannelEntity>> _handleDioException(
    DioException e,
    String url,
  ) async {
    if (localDataSource != null) {
      final cached = await localDataSource!.getCachedChannels(url);
      if (cached.isNotEmpty) return cached;
    }
    throw Exception('Error descargando lista M3U: ${e.message}');
  }

  @override
  Future<List<ChannelEntity>> loadFromFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('El archivo local no existe: $filePath');
      }

      final bytes = await file.readAsBytes();
      return await IptvIsolateRunner.parseM3uBytes(bytes);
    } catch (e) {
      throw Exception('Error leyendo archivo M3U local: $e');
    }
  }

  @override
  List<ChannelEntity> parseContent(String content) {
    return ChunkedM3uParser.parse(content);
  }

  @override
  Future<List<ChannelEntity>> getChannelsPaginated({
    required List<ChannelEntity> allChannels,
    int offset = 0,
    int limit = 50,
    String? category,
    String? query,
  }) async {
    var filtered = allChannels;

    if (category != null && category.isNotEmpty && category != 'Todos') {
      filtered = filtered
          .where((c) => c.category.toLowerCase() == category.toLowerCase())
          .toList();
    }

    if (query != null && query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      filtered =
          filtered.where((c) => c.name.toLowerCase().contains(q)).toList();
    }

    if (offset >= filtered.length) {
      return [];
    }

    final end =
        (offset + limit < filtered.length) ? offset + limit : filtered.length;
    return filtered.sublist(offset, end);
  }
}
