import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/isar_service.dart';
import '../../data/repositories/media_track_preference_repository_impl.dart';
import '../../domain/repositories/media_track_preference_repository.dart';

/// Proveedor del repositorio de persistencia de pistas multimedia por medio/canal.
final mediaTrackPreferenceRepositoryProvider =
    Provider<MediaTrackPreferenceRepository?>((ref) {
  try {
    final isar = ref.watch(isarProvider);
    return MediaTrackPreferenceRepositoryImpl(isar);
  } catch (_) {
    // Si isarProvider no está sobreescrito (ej. en ciertos tests o entornos ligeros), retornar null
    return null;
  }
});
