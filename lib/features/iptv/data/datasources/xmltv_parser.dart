import '../../domain/entities/epg_programme_entity.dart';
import 'parsers/chunked_xmltv_parser.dart';

class XmltvParser {
  /// Parsea una cadena XML con formato XMLTV y devuelve la lista de programas
  static List<EpgProgrammeEntity> parse(String xmlContent) {
    return ChunkedXmltvParser.parse(xmlContent);
  }

  /// Parsea fechas XMLTV típicas: "YYYYMMDDhhmmss +0100", "YYYYMMDDhhmmss -0300" o "YYYYMMDDhhmmss"
  static DateTime? parseXmltvDate(String raw) {
    return ChunkedXmltvParser.parseXmltvDate(raw);
  }
}
