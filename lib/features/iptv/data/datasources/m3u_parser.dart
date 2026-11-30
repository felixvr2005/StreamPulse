import '../../domain/entities/channel_entity.dart';
import 'parsers/chunked_m3u_parser.dart';

class M3uParser {
  /// Parsea una cadena de texto M3U/M3U8 y devuelve una lista de [ChannelEntity].
  static List<ChannelEntity> parse(String content) {
    return ChunkedM3uParser.parse(content);
  }
}
