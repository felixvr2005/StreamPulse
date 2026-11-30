enum CastProtocol {
  chromecast,
  dlna,
  airplay,
  genericSmartTv,
}

class CastDeviceEntity {
  final String id;
  final String name;
  final CastProtocol protocol;
  final String host;
  final int port;
  final bool isConnected;
  final String? controlUrl;
  final String? avTransportUrl;
  final String? renderingControlUrl;
  final String? serviceType;

  const CastDeviceEntity({
    required this.id,
    required this.name,
    required this.protocol,
    required this.host,
    this.port = 8009,
    this.isConnected = false,
    this.controlUrl,
    this.avTransportUrl,
    this.renderingControlUrl,
    this.serviceType,
  });

  String get endpoint => '$host:$port';

  CastDeviceEntity copyWith({
    String? id,
    String? name,
    CastProtocol? protocol,
    String? host,
    int? port,
    bool? isConnected,
    String? controlUrl,
    String? avTransportUrl,
    String? renderingControlUrl,
    String? serviceType,
  }) {
    return CastDeviceEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      protocol: protocol ?? this.protocol,
      host: host ?? this.host,
      port: port ?? this.port,
      isConnected: isConnected ?? this.isConnected,
      controlUrl: controlUrl ?? this.controlUrl,
      avTransportUrl: avTransportUrl ?? this.avTransportUrl,
      renderingControlUrl: renderingControlUrl ?? this.renderingControlUrl,
      serviceType: serviceType ?? this.serviceType,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'protocol': protocol.name,
        'host': host,
        'port': port,
        'isConnected': isConnected,
        'controlUrl': controlUrl,
        'avTransportUrl': avTransportUrl,
        'renderingControlUrl': renderingControlUrl,
        'serviceType': serviceType,
      };

  factory CastDeviceEntity.fromJson(Map<String, dynamic> json) {
    return CastDeviceEntity(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Dispositivo',
      protocol: CastProtocol.values.firstWhere(
        (e) => e.name == json['protocol'],
        orElse: () => CastProtocol.dlna,
      ),
      host: json['host'] as String? ?? '127.0.0.1',
      port: (json['port'] as num?)?.toInt() ?? 8009,
      isConnected: json['isConnected'] as bool? ?? false,
      controlUrl: json['controlUrl'] as String?,
      avTransportUrl: json['avTransportUrl'] as String?,
      renderingControlUrl: json['renderingControlUrl'] as String?,
      serviceType: json['serviceType'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CastDeviceEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'CastDeviceEntity(id: $id, name: $name, protocol: $protocol, host: $host, connected: $isConnected)';
}
