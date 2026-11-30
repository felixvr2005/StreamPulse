import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/iptv/data/datasources/xmltv_parser.dart';

void main() {
  group('XmltvParser Tests', () {
    test('parses XMLTV dates with positive and negative offsets', () {
      final datePos = XmltvParser.parseXmltvDate('20261116140000 +0100');
      expect(datePos, isNotNull);
      expect(datePos!.year, 2026);
      expect(datePos.month, 11);
      expect(datePos.day, 16);

      final dateNeg = XmltvParser.parseXmltvDate('20261116140000 -0300');
      expect(dateNeg, isNotNull);
      expect(dateNeg!.year, 2026);

      final dateNoOffset = XmltvParser.parseXmltvDate('20261116140000');
      expect(dateNoOffset, isNotNull);
      expect(dateNoOffset!.hour, 14);
    });

    test('parses full XMLTV sample with sports events', () {
      const sampleXml = '''<?xml version="1.0" encoding="UTF-8"?>
<tv generator-info-name="WebGrab+Plus">
  <channel id="dazn1.es">
    <display-name>DAZN 1 HD</display-name>
  </channel>
  <programme start="20261116140000 +0100" stop="20261116160000 +0100" channel="dazn1.es">
    <title lang="es">Gran Premio de Mónaco - Carrera</title>
    <desc lang="es">Carrera del campeonato de Fórmula 1 en el circuito urbano de Montecarlo.</desc>
    <category lang="es">Deportes</category>
    <icon src="https://example.com/f1.jpg" />
  </programme>
  <programme start="20261116210000 +0100" stop="20261116230000 +0100" channel="dazn1.es">
    <title lang="es">Real Madrid vs FC Barcelona</title>
    <desc lang="es">El Clásico de LaLiga en directo.</desc>
    <category lang="es">Fútbol</category>
  </programme>
</tv>
''';

      final programmes = XmltvParser.parse(sampleXml);

      expect(programmes.length, 2);

      // Primer evento (F1)
      final f1 = programmes[0];
      expect(f1.channelId, 'dazn1.es');
      expect(f1.title, 'Gran Premio de Mónaco - Carrera');
      expect(f1.category, 'Deportes');
      expect(f1.iconUrl, 'https://example.com/f1.jpg');
      expect(f1.description, contains('Fórmula 1'));

      // Segundo evento (Fútbol)
      final futbol = programmes[1];
      expect(futbol.channelId, 'dazn1.es');
      expect(futbol.title, 'Real Madrid vs FC Barcelona');
      expect(futbol.category, 'Fútbol');
      expect(futbol.formattedTimeRange, isNotEmpty);
    });

    test('handles empty or invalid XML without throwing', () {
      expect(XmltvParser.parse(''), isEmpty);
      expect(XmltvParser.parse('<<<invalid xml>>>'), isEmpty);
    });
  });
}
