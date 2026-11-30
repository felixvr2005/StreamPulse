/// Entidad inmutable que representa un nodo par (peer) dentro del enjambre P2P.
class PeerNode {
  final String id;
  final String ip;
  final int port;
  final double latencyMs;
  final double downloadSpeedBps;
  final double uploadSpeedBps;
  final double healthScore; // 0.0 .. 100.0
  final double reputation; // 0.0 .. 1.0
  final bool isLocalNetwork;
  final bool isConnected;
  final DateTime lastSeen;
  final int failedAttempts;
  final double currentScore;

  const PeerNode({
    required this.id,
    required this.ip,
    required this.port,
    this.latencyMs = 999.0,
    this.downloadSpeedBps = 0.0,
    this.uploadSpeedBps = 0.0,
    this.healthScore = 100.0,
    this.reputation = 1.0,
    this.isLocalNetwork = false,
    this.isConnected = false,
    DateTime? lastSeen,
    this.failedAttempts = 0,
    this.currentScore = 0.0,
  }) : lastSeen = lastSeen ?? const _DefaultEpoch();

  bool get isHealthy => healthScore >= 50.0 && failedAttempts < 3;

  String get downloadSpeedFormatted => _formatSpeed(downloadSpeedBps);
  String get uploadSpeedFormatted => _formatSpeed(uploadSpeedBps);

  String get latencyFormatted {
    if (latencyMs >= 999.0) return '>999 ms';
    return '${latencyMs.toStringAsFixed(0)} ms';
  }

  String get endpoint => '$ip:$port';

  static String _formatSpeed(double bytesPerSec) {
    if (bytesPerSec <= 0) return '0 KB/s';
    final kbps = bytesPerSec / 1024;
    if (kbps < 1024) {
      return '${kbps.toStringAsFixed(1)} KB/s';
    }
    final mbps = kbps / 1024;
    return '${mbps.toStringAsFixed(1)} MB/s';
  }

  PeerNode copyWith({
    String? id,
    String? ip,
    int? port,
    double? latencyMs,
    double? downloadSpeedBps,
    double? uploadSpeedBps,
    double? healthScore,
    double? reputation,
    bool? isLocalNetwork,
    bool? isConnected,
    DateTime? lastSeen,
    int? failedAttempts,
    double? currentScore,
  }) {
    return PeerNode(
      id: id ?? this.id,
      ip: ip ?? this.ip,
      port: port ?? this.port,
      latencyMs: latencyMs ?? this.latencyMs,
      downloadSpeedBps: downloadSpeedBps ?? this.downloadSpeedBps,
      uploadSpeedBps: uploadSpeedBps ?? this.uploadSpeedBps,
      healthScore: healthScore ?? this.healthScore,
      reputation: reputation ?? this.reputation,
      isLocalNetwork: isLocalNetwork ?? this.isLocalNetwork,
      isConnected: isConnected ?? this.isConnected,
      lastSeen: lastSeen ?? this.lastSeen,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      currentScore: currentScore ?? this.currentScore,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ip': ip,
        'port': port,
        'latencyMs': latencyMs,
        'downloadSpeedBps': downloadSpeedBps,
        'uploadSpeedBps': uploadSpeedBps,
        'healthScore': healthScore,
        'reputation': reputation,
        'isLocalNetwork': isLocalNetwork,
        'isConnected': isConnected,
        'lastSeen': lastSeen.millisecondsSinceEpoch,
        'failedAttempts': failedAttempts,
        'currentScore': currentScore,
      };

  factory PeerNode.fromJson(Map<String, dynamic> json) {
    DateTime lastSeen = DateTime.now();
    if (json['lastSeen'] != null) {
      lastSeen = DateTime.fromMillisecondsSinceEpoch(json['lastSeen'] as int);
    }

    return PeerNode(
      id: json['id'] as String? ?? '',
      ip: json['ip'] as String? ?? '127.0.0.1',
      port: (json['port'] as num?)?.toInt() ?? 6881,
      latencyMs: (json['latencyMs'] as num?)?.toDouble() ?? 999.0,
      downloadSpeedBps: (json['downloadSpeedBps'] as num?)?.toDouble() ?? 0.0,
      uploadSpeedBps: (json['uploadSpeedBps'] as num?)?.toDouble() ?? 0.0,
      healthScore: (json['healthScore'] as num?)?.toDouble() ?? 100.0,
      reputation: (json['reputation'] as num?)?.toDouble() ?? 1.0,
      isLocalNetwork: json['isLocalNetwork'] as bool? ?? false,
      isConnected: json['isConnected'] as bool? ?? false,
      lastSeen: lastSeen,
      failedAttempts: (json['failedAttempts'] as num?)?.toInt() ?? 0,
      currentScore: (json['currentScore'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PeerNode &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          ip == other.ip &&
          port == other.port &&
          isConnected == other.isConnected;

  @override
  int get hashCode => id.hashCode ^ ip.hashCode ^ port.hashCode ^ isConnected.hashCode;
}

class _DefaultEpoch implements DateTime {
  const _DefaultEpoch();

  @override
  bool isAfter(DateTime other) => microsecondsSinceEpoch > other.microsecondsSinceEpoch;
  @override
  bool isBefore(DateTime other) => microsecondsSinceEpoch < other.microsecondsSinceEpoch;
  @override
  bool isAtSameMomentAs(DateTime other) => microsecondsSinceEpoch == other.microsecondsSinceEpoch;
  @override
  int compareTo(DateTime other) => microsecondsSinceEpoch.compareTo(other.microsecondsSinceEpoch);
  @override
  DateTime toLocal() => this;
  @override
  DateTime toUtc() => this;
  @override
  String toIso8601String() => '1970-01-01T00:00:00.000Z';
  @override
  int get year => 1970;
  @override
  int get month => 1;
  @override
  int get day => 1;
  @override
  int get hour => 0;
  @override
  int get minute => 0;
  @override
  int get second => 0;
  @override
  int get millisecond => 0;
  @override
  int get microsecond => 0;
  @override
  int get millisecondsSinceEpoch => 0;
  @override
  int get microsecondsSinceEpoch => 0;
  @override
  String get timeZoneName => 'UTC';
  @override
  Duration get timeZoneOffset => Duration.zero;
  @override
  DateTime add(Duration duration) => DateTime.fromMicrosecondsSinceEpoch(duration.inMicroseconds);
  @override
  DateTime subtract(Duration duration) => DateTime.fromMicrosecondsSinceEpoch(-duration.inMicroseconds);
  @override
  Duration difference(DateTime other) => Duration(microseconds: -other.microsecondsSinceEpoch);
  @override
  int get weekday => 4;
  @override
  bool get isUtc => true;
  @override
  String toString() => '1970-01-01 00:00:00.000Z';
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DateTime && other.microsecondsSinceEpoch == 0);
  @override
  int get hashCode => 0;
}
