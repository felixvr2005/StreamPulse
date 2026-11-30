import '../entities/cast_device_entity.dart';
import '../entities/media_metadata_entity.dart';
import '../entities/remote_playback_state.dart';

/// Contrato universal del patrón Strategy/Adapter para protocolos de emisión (Google Cast, AirPlay, DLNA, Smart TVs).
abstract interface class ICastProtocolAdapter {
  /// Identificador del protocolo soportado.
  CastProtocol get protocol;

  /// Flujo continuo y reactivo del estado de reproducción remota.
  Stream<RemotePlaybackState> get stateStream;

  /// Estado actual síncrono en memoria.
  RemotePlaybackState get currentState;

  /// Establece comunicación y sesión de control con el dispositivo receptor.
  Future<bool> connect(CastDeviceEntity device);

  /// Carga y transmite el contenido multimedia hacia la pantalla externa.
  Future<bool> loadMedia(MediaMetadataEntity metadata);

  /// Reanuda la reproducción en el receptor remoto.
  Future<bool> play();

  /// Pausa la reproducción en el receptor remoto.
  Future<bool> pause();

  /// Desplaza la reproducción a una marca de tiempo absoluta.
  Future<bool> seek(Duration position);

  /// Modifica el volumen en la pantalla receptora (0.0 a 1.0).
  Future<bool> setVolume(double volume);

  /// Silencia o restaura el sonido en la pantalla receptora.
  Future<bool> setMute(bool isMuted);

  /// Detiene por completo la transmisión remota.
  Future<bool> stop();

  /// Finaliza la sesión y libera recursos de red.
  Future<void> disconnect();

  /// Consulta el estado de reproducción y progreso en el receptor remoto.
  Future<RemotePlaybackState> queryCurrentStatus();

  /// Cierra controladores y recursos activos.
  void dispose();
}
