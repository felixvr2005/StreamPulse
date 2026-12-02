/// Validador centralizado de URLs externas para prevenir SSRF, esquemas peligrosos
/// (`javascript:`, `data:`, `file:`) y acceso a redes internas / metadatos cloud.
class UrlSecurityValidator {
  const UrlSecurityValidator._();

  static bool isSafeExternalUrl(String rawUrl, {bool requireHttps = false}) {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return false;
    }

    final scheme = uri.scheme.toLowerCase();
    if (requireHttps) {
      if (scheme != 'https') return false;
    } else if (scheme != 'http' && scheme != 'https') {
      return false;
    }

    final host = uri.host.toLowerCase();
    if (_isPrivateOrLocalHost(host)) {
      return false;
    }

    return true;
  }

  static bool _isPrivateOrLocalHost(String host) {
    if (host == 'localhost' ||
        host == '::1' ||
        host == '[::1]' ||
        host == '0.0.0.0' ||
        host.endsWith('.local') ||
        host.endsWith('.internal')) {
      return true;
    }

    final ipv4Match = RegExp(r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$')
        .firstMatch(host);
    if (ipv4Match != null) {
      final a = int.tryParse(ipv4Match.group(1)!) ?? -1;
      final b = int.tryParse(ipv4Match.group(2)!) ?? -1;
      if (a == 127 || a == 10 || a == 0) return true;
      if (a == 169 && b == 254) return true; // Cloud metadata & link-local
      if (a == 192 && b == 168) return true;
      if (a == 172 && b >= 16 && b <= 31) return true;
    }

    return false;
  }
}
