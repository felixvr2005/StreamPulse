import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

import '../../domain/entities/cast_device_entity.dart';

/// Cliente de descubrimiento de red SSDP (Simple Service Discovery Protocol) sobre UDP Multicast.
class SsdpDiscoveryClient {
  static const String ssdpMulticastAddress = '239.255.255.250';
  static const int ssdpPort = 1900;

  final Duration timeout;
  final RawDatagramSocket Function()? socketFactory;

  SsdpDiscoveryClient({
    this.timeout = const Duration(seconds: 2),
    this.socketFactory,
  });

  /// Busca dispositivos reproductores UPnP / DLNA (MediaRenderer) en la red local.
  Future<List<CastDeviceEntity>> searchMediaRenderers() async {
    final discovered = <String, CastDeviceEntity>{};
    RawDatagramSocket? socket;

    try {
      socket = await _bindSocket();
      final mSearchPayload = _buildMSearchDatagram();
      final multicastAddress = InternetAddress(ssdpMulticastAddress);
      socket.send(mSearchPayload, multicastAddress, ssdpPort);

      final completer = Completer<List<CastDeviceEntity>>();

      final sub = socket.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          final datagram = socket?.receive();
          if (datagram != null) {
            final response = utf8.decode(datagram.data, allowMalformed: true);
            final device = _parseSsdpResponse(response, datagram.address.address);
            if (device != null) {
              discovered[device.id] = device;
            }
          }
        }
      });

      Timer(timeout, () {
        if (!completer.isCompleted) {
          sub.cancel();
          socket?.close();
          completer.complete(discovered.values.toList());
        }
      });

      return await completer.future;
    } catch (e) {
      debugPrint('[SsdpDiscoveryClient] Error durante escaneo SSDP: $e');
      socket?.close();
      return discovered.values.toList();
    }
  }

  Future<RawDatagramSocket> _bindSocket() async {
    if (socketFactory != null) {
      return socketFactory!();
    }
    final socket = await RawDatagramSocket.bind(
      InternetAddress.anyIPv4,
      0,
      reuseAddress: true,
      reusePort: false,
    );
    socket.broadcastEnabled = true;
    socket.multicastLoopback = false;
    return socket;
  }

  List<int> _buildMSearchDatagram() {
    return utf8.encode(
      'M-SEARCH * HTTP/1.1\r\n'
      'HOST: $ssdpMulticastAddress:$ssdpPort\r\n'
      'MAN: "ssdp:discover"\r\n'
      'MX: 2\r\n'
      'ST: urn:schemas-upnp-org:device:MediaRenderer:1\r\n\r\n',
    );
  }

  /// Parsea la cabecera HTTP de respuesta SSDP.
  CastDeviceEntity? _parseSsdpResponse(String response, String senderIp) {
    if (!response.contains('HTTP/1.1 200 OK') && !response.contains('NOTIFY')) {
      return null;
    }

    final headers = <String, String>{};
    final lines = response.split('\r\n');
    for (final line in lines) {
      final separatorIndex = line.indexOf(':');
      if (separatorIndex > 0) {
        final key = line.substring(0, separatorIndex).trim().toUpperCase();
        final value = line.substring(separatorIndex + 1).trim();
        headers[key] = value;
      }
    }

    final usn = headers['USN'] ?? headers['SERVER'] ?? 'dlna_$senderIp';
    final location = headers['LOCATION'] ?? '';
    final friendlyName = _extractNameFromUsnOrServer(headers['SERVER'], senderIp);

    return CastDeviceEntity(
      id: 'dlna_$usn',
      name: friendlyName,
      protocol: CastProtocol.dlna,
      host: senderIp,
      port: _extractPortFromLocation(location, 8080),
      controlUrl: location.isNotEmpty ? location : 'http://$senderIp:8080/upnp/control/AVTransport',
      avTransportUrl: 'http://$senderIp:8080/upnp/control/AVTransport',
      renderingControlUrl: 'http://$senderIp:8080/upnp/control/RenderingControl',
      serviceType: 'urn:schemas-upnp-org:service:AVTransport:1',
    );
  }

  String _extractNameFromUsnOrServer(String? server, String ip) {
    if (server != null && server.isNotEmpty) {
      if (server.contains('/')) {
        return 'Smart TV DLNA (${server.split('/').first})';
      }
      return 'Smart TV DLNA ($server)';
    }
    return 'Smart TV DLNA ($ip)';
  }

  int _extractPortFromLocation(String location, int fallback) {
    try {
      final uri = Uri.tryParse(location);
      if (uri != null && uri.hasPort) {
        return uri.port;
      }
    } catch (_) {}
    return fallback;
  }
}
