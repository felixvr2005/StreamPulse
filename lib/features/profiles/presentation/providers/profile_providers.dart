import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../../core/storage/isar_service.dart';
import '../../data/models/user_profile.dart';

/// Notifier para gestionar la lista de perfiles y la creación/eliminación
class ProfilesNotifier extends AsyncNotifier<List<UserProfile>> {
  late final Isar _isar;

  @override
  Future<List<UserProfile>> build() async {
    _isar = ref.watch(isarProvider);
    final profiles = await _isar.userProfiles.where().findAll();

    // Si es la primera vez que se inicia la app y no hay perfiles, crear uno por defecto
    if (profiles.isEmpty) {
      final defaultProfile = UserProfile()
        ..profileId = 'profile-default'
        ..name = 'Principal'
        ..avatarColor = 0xFFE50914 // Rojo estilo Netflix
        ..isKidsMode = false
        ..createdAt = DateTime.now();

      await _isar.writeTxn(() async {
        await _isar.userProfiles.put(defaultProfile);
      });

      return [defaultProfile];
    }

    return profiles;
  }

  Future<void> addProfile({
    required String name,
    required int avatarColor,
    bool isKidsMode = false,
  }) async {
    final newProfile = UserProfile()
      ..profileId = 'profile-${DateTime.now().millisecondsSinceEpoch}'
      ..name = name
      ..avatarColor = avatarColor
      ..isKidsMode = isKidsMode
      ..createdAt = DateTime.now();

    await _isar.writeTxn(() async {
      await _isar.userProfiles.put(newProfile);
    });

    state = AsyncData(await _isar.userProfiles.where().findAll());
  }

  Future<void> deleteProfile(String profileId) async {
    await _isar.writeTxn(() async {
      final profile = await _isar.userProfiles
          .filter()
          .profileIdEqualTo(profileId)
          .findFirst();
      if (profile != null) {
        await _isar.userProfiles.delete(profile.id);
      }
    });

    state = AsyncData(await _isar.userProfiles.where().findAll());
  }
}

final profilesProvider =
    AsyncNotifierProvider<ProfilesNotifier, List<UserProfile>>(
  ProfilesNotifier.new,
);

/// Perfil actualmente seleccionado
class CurrentProfileNotifier extends Notifier<UserProfile?> {
  @override
  UserProfile? build() {
    final profilesAsync = ref.watch(profilesProvider);
    return profilesAsync.asData?.value.firstOrNull;
  }

  void selectProfile(UserProfile profile) {
    state = profile;
  }
}

final currentProfileProvider =
    NotifierProvider<CurrentProfileNotifier, UserProfile?>(
  CurrentProfileNotifier.new,
);
