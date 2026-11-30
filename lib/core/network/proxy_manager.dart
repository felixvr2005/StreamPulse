import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProxyNode {
  final String label;
  final String countryCode; // 'ES', 'UK', 'US', etc.
  final String host;
  final int port;
  final String? username;
  final String? password;

  const ProxyNode({
    required this.label,
    required this.countryCode,
    required this.host,
    required this.port,
    this.username,
    this.password,
  });

  String get proxyUrl => '$host:$port';
}

class ProxyManager {
  final List<ProxyNode> proxies;
  ProxyNode? _activeProxy;

  ProxyManager({
    this.proxies = const [
      ProxyNode(label: 'España Residencial', countryCode: 'ES', host: 'es-proxy.example.com', port: 8080),
      ProxyNode(label: 'Reino Unido Sports', countryCode: 'UK', host: 'uk-proxy.example.com', port: 8080),
      ProxyNode(label: 'Estados Unidos OTT', countryCode: 'US', host: 'us-proxy.example.com', port: 8080),
    ],
  });

  ProxyNode? get activeProxy => _activeProxy;

  void selectProxyForCountry(String countryCode) {
    _activeProxy = proxies.firstWhere(
      (p) => p.countryCode.toUpperCase() == countryCode.toUpperCase(),
      orElse: () => proxies.first,
    );
  }

  void clearProxy() {
    _activeProxy = null;
  }
}

final proxyManagerProvider = Provider<ProxyManager>((ref) {
  return ProxyManager();
});
