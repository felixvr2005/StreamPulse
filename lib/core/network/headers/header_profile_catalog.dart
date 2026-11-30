import '../header_profile.dart';

abstract class HeaderProfileCatalog {
  /// Perfil estándar Chrome macOS
  static const HeaderProfile standard = HeaderProfile(
    name: 'Standard Chrome',
    userAgent:
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
  );

  /// Perfil VLC MediaPlayer (altamente aceptado por proveedores IPTV y streams TS)
  static const HeaderProfile vlc = HeaderProfile(
    name: 'VLC MediaPlayer',
    userAgent: 'VLC/3.0.18 LibVLC/3.0.18',
  );

  /// Perfil ExoPlayer Native (para streams Android / IPTV Xtream)
  static const HeaderProfile exoPlayer = HeaderProfile(
    name: 'ExoPlayer Native',
    userAgent: 'ExoPlayerLib/2.19.1 (Linux; Android 13; en_US)',
  );

  /// Perfil Safari iOS / Apple TV (para streams HLS nativos de iOS)
  static const HeaderProfile safariIos = HeaderProfile(
    name: 'Safari iOS',
    userAgent:
        'Mozilla/5.0 (iPhone; CPU iPhone OS 17_4 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.4 Mobile/15E148 Safari/604.1',
  );

  /// Perfil Smart TV OTT / Android TV
  static const HeaderProfile smartTv = HeaderProfile(
    name: 'Smart TV OTT',
    userAgent:
        'Mozilla/5.0 (Linux; GoogleTV 12; BRAVIA 4K VH2) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/108.0.0.0 Safari/537.36',
  );

  /// Orden de rotación por defecto ante error HTTP 403 Forbidden:
  /// VLC -> ExoPlayer -> Safari iOS -> Smart TV -> Standard
  static const List<HeaderProfile> defaultRotationOrder = [
    vlc,
    exoPlayer,
    safariIos,
    smartTv,
    standard,
  ];
}
