import '../entities/channel_entity.dart';

abstract class IptvRepository {
  /// Descarga y parsea una lista M3U desde una URL remota vía HTTP/HTTPS
  /// Soporta descompresión GZIP automática, caché diferencial 304 e Isar
  Future<List<ChannelEntity>> loadFromUrl(
    String url, {
    bool forceRefresh = false,
  });

  /// Lee y parsea una lista M3U desde la ruta de un archivo local (soporta .gz)
  Future<List<ChannelEntity>> loadFromFile(String filePath);

  /// Parsea directamente el contenido de texto de un archivo M3U/M3U8
  List<ChannelEntity> parseContent(String content);

  /// Obtiene canales de forma paginada para listas masivas (Prompt 35)
  Future<List<ChannelEntity>> getChannelsPaginated({
    required List<ChannelEntity> allChannels,
    int offset = 0,
    int limit = 50,
    String? category,
    String? query,
  });
}
