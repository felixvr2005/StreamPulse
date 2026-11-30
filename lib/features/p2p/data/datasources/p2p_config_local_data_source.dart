import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/bandwidth_throttle_config.dart';

/// Fuente de datos local para la persistencia de configuraciones de ancho de banda P2P.
class P2PConfigLocalDataSource {
  static const String _kFileName = 'streampulse_p2p_config_v1.json';
  final String? customDirectoryPath;

  P2PConfigLocalDataSource({this.customDirectoryPath});

  final StreamController<BandwidthThrottleConfig> _configController =
      StreamController<BandwidthThrottleConfig>.broadcast();

  BandwidthThrottleConfig? _cachedConfig;

  Stream<BandwidthThrottleConfig> watchConfig() => _configController.stream;

  Future<File> _getFile() async {
    if (customDirectoryPath != null) {
      return File('$customDirectoryPath/$_kFileName');
    }
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_kFileName');
  }

  Future<BandwidthThrottleConfig> getConfig() async {
    if (_cachedConfig != null) return _cachedConfig!;

    try {
      final file = await _getFile();
      if (!await file.exists()) {
        _cachedConfig = const BandwidthThrottleConfig();
        return _cachedConfig!;
      }

      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        _cachedConfig = const BandwidthThrottleConfig();
        return _cachedConfig!;
      }

      final dynamic decoded = jsonDecode(content);
      if (decoded is Map<String, dynamic>) {
        _cachedConfig = BandwidthThrottleConfig.fromJson(decoded);
      } else {
        _cachedConfig = const BandwidthThrottleConfig();
      }
    } catch (_) {
      _cachedConfig = const BandwidthThrottleConfig();
    }

    return _cachedConfig!;
  }

  Future<void> saveConfig(BandwidthThrottleConfig config) async {
    _cachedConfig = config;
    _configController.add(config);

    try {
      final file = await _getFile();
      final temp = File('${file.path}.tmp');
      await temp.writeAsString(jsonEncode(config.toJson()));
      if (await file.exists()) {
        await file.delete();
      }
      await temp.rename(file.path);
    } catch (_) {}
  }

  void dispose() {
    _configController.close();
  }
}
