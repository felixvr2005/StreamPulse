import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:xml/xml.dart';

/// Cliente HTTP SOAP para interactuar con servicios UPnP AVTransport y RenderingControl.
class UpnpSoapClient {
  final Future<String?> Function(String url, String soapAction, String body)? customPoster;

  UpnpSoapClient({this.customPoster});

  static const String avTransportService = 'urn:schemas-upnp-org:service:AVTransport:1';
  static const String renderingControlService = 'urn:schemas-upnp-org:service:RenderingControl:1';

  /// Asigna la URI del stream a reproducir.
  Future<bool> setAvTransportUri({
    required String controlUrl,
    required String mediaUrl,
    required String title,
  }) async {
    final didlMetadata = _buildDidlLite(mediaUrl, title);
    final escapedMetadata = const HtmlEscape().convert(didlMetadata);

    final body = _wrapSoapEnvelope(
      action: 'SetAVTransportURI',
      serviceType: avTransportService,
      arguments: {
        'InstanceID': '0',
        'CurrentURI': mediaUrl,
        'CurrentURIMetaData': escapedMetadata,
      },
    );

    return await _postSoap(controlUrl, '$avTransportService#SetAVTransportURI', body);
  }

  /// Inicia la reproducción en la TV.
  Future<bool> play(String controlUrl) async {
    final body = _wrapSoapEnvelope(
      action: 'Play',
      serviceType: avTransportService,
      arguments: {'InstanceID': '0', 'Speed': '1'},
    );
    return await _postSoap(controlUrl, '$avTransportService#Play', body);
  }

  /// Pausa la reproducción en la TV.
  Future<bool> pause(String controlUrl) async {
    final body = _wrapSoapEnvelope(
      action: 'Pause',
      serviceType: avTransportService,
      arguments: {'InstanceID': '0'},
    );
    return await _postSoap(controlUrl, '$avTransportService#Pause', body);
  }

  /// Desplaza la reproducción a una marca de tiempo absoluta (REL_TIME).
  Future<bool> seek(String controlUrl, Duration position) async {
    final timeStr = _formatRelTime(position);
    final body = _wrapSoapEnvelope(
      action: 'Seek',
      serviceType: avTransportService,
      arguments: {
        'InstanceID': '0',
        'Unit': 'REL_TIME',
        'Target': timeStr,
      },
    );
    return await _postSoap(controlUrl, '$avTransportService#Seek', body);
  }

  /// Detiene la reproducción en la TV.
  Future<bool> stop(String controlUrl) async {
    final body = _wrapSoapEnvelope(
      action: 'Stop',
      serviceType: avTransportService,
      arguments: {'InstanceID': '0'},
    );
    return await _postSoap(controlUrl, '$avTransportService#Stop', body);
  }

  /// Consulta la posición y duración actual del contenido en reproducción.
  Future<Map<String, Duration>?> getPositionInfo(String controlUrl) async {
    final body = _wrapSoapEnvelope(
      action: 'GetPositionInfo',
      serviceType: avTransportService,
      arguments: {'InstanceID': '0'},
    );

    try {
      final responseXml = await _postSoapRaw(controlUrl, '$avTransportService#GetPositionInfo', body);
      if (responseXml == null) return null;

      final document = XmlDocument.parse(responseXml);
      final trackDurationStr = document.findAllElements('TrackDuration').firstOrNull?.innerText ?? '';
      final relTimeStr = document.findAllElements('RelTime').firstOrNull?.innerText ?? '';

      return {
        'TrackDuration': _parseDuration(trackDurationStr),
        'RelTime': _parseDuration(relTimeStr),
      };
    } catch (e) {
      debugPrint('[UpnpSoapClient] Error en GetPositionInfo: $e');
      return null;
    }
  }

  /// Modifica el volumen en RenderingControl (0..100).
  Future<bool> setVolume(String renderingControlUrl, int volumePercent) async {
    final body = _wrapSoapEnvelope(
      action: 'SetVolume',
      serviceType: renderingControlService,
      arguments: {
        'InstanceID': '0',
        'Channel': 'Master',
        'DesiredVolume': volumePercent.clamp(0, 100).toString(),
      },
    );
    return await _postSoap(renderingControlUrl, '$renderingControlService#SetVolume', body);
  }

  /// Silencia o desilencia el audio en RenderingControl.
  Future<bool> setMute(String renderingControlUrl, bool isMuted) async {
    final body = _wrapSoapEnvelope(
      action: 'SetMute',
      serviceType: renderingControlService,
      arguments: {
        'InstanceID': '0',
        'Channel': 'Master',
        'DesiredMute': isMuted ? '1' : '0',
      },
    );
    return await _postSoap(renderingControlUrl, '$renderingControlService#SetMute', body);
  }

  String _wrapSoapEnvelope({
    required String action,
    required String serviceType,
    required Map<String, String> arguments,
  }) {
    final argsXml = arguments.entries
        .map((e) => '<${e.key}>${e.value}</${e.key}>')
        .join();

    return '<?xml version="1.0" encoding="utf-8"?>\r\n'
        '<s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/" s:encodingStyle="http://schemas.xmlsoap.org/soap/encoding/">\r\n'
        '  <s:Body>\r\n'
        '    <u:$action xmlns:u="$serviceType">\r\n'
        '      $argsXml\r\n'
        '    </u:$action>\r\n'
        '  </s:Body>\r\n'
        '</s:Envelope>';
  }

  String _buildDidlLite(String mediaUrl, String title) {
    return '<DIDL-Lite xmlns="urn:schemas-upnp-org:metadata-1-0/DIDL-Lite/" '
        'xmlns:dc="http://purl.org/dc/elements/1.1/" '
        'xmlns:upnp="urn:schemas-upnp-org:metadata-1-0/upnp/">'
        '<item id="0" parentID="-1" restricted="1">'
        '<dc:title>$title</dc:title>'
        '<upnp:class>object.item.videoItem</upnp:class>'
        '<res protocolInfo="http-get:*:video/mp4:*">$mediaUrl</res>'
        '</item>'
        '</DIDL-Lite>';
  }

  String _formatRelTime(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  Duration _parseDuration(String timeStr) {
    if (timeStr.isEmpty || timeStr == 'NOT_IMPLEMENTED') return Duration.zero;
    final parts = timeStr.split(':');
    if (parts.length == 3) {
      final hours = int.tryParse(parts[0]) ?? 0;
      final minutes = int.tryParse(parts[1]) ?? 0;
      final secondsParts = parts[2].split('.');
      final seconds = int.tryParse(secondsParts[0]) ?? 0;
      final ms = secondsParts.length > 1 ? (int.tryParse(secondsParts[1]) ?? 0) : 0;
      return Duration(hours: hours, minutes: minutes, seconds: seconds, milliseconds: ms);
    }
    return Duration.zero;
  }

  Future<bool> _postSoap(String url, String soapAction, String body) async {
    final res = await _postSoapRaw(url, soapAction, body);
    return res != null;
  }

  Future<String?> _postSoapRaw(String url, String soapAction, String body) async {
    if (customPoster != null) {
      try {
        return await customPoster!(url, soapAction, body);
      } catch (e) {
        debugPrint('[UpnpSoapClient] Custom poster error: $e');
        return null;
      }
    }

    HttpClient? client;
    try {
      final uri = Uri.parse(url);
      client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 3);

      final req = await client.postUrl(uri);
      req.headers.set('Content-Type', 'text/xml; charset="utf-8"');
      req.headers.set('SOAPACTION', '"$soapAction"');
      req.write(body);

      final resp = await req.close();
      final responseBody = await resp.transform(utf8.decoder).join();

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        return responseBody;
      }
      return null;
    } catch (e) {
      debugPrint('[UpnpSoapClient] Error en solicitud HTTP SOAP: $e');
      return null;
    } finally {
      client?.close();
    }
  }
}
