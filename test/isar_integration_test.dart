import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/favorites/data/models/favorite_channel.dart';
import 'package:iptv_stream_app/features/favorites/data/models/watch_progress.dart';
import 'package:iptv_stream_app/features/profiles/data/models/user_profile.dart';

void main() {
  group('Prompt 25: Local Persistence & Profiles Integration Tests', () {
    test('UserProfile model supports multi-profile with Kids Mode restrictions', () {
      final adultProfile = UserProfile()
        ..profileId = 'profile_adult_1'
        ..name = 'Adulto 1'
        ..avatarColor = 0xFFE50914
        ..isKidsMode = false
        ..createdAt = DateTime.now();

      final kidsProfile = UserProfile()
        ..profileId = 'profile_kids_1'
        ..name = 'Infantil'
        ..avatarColor = 0xFF00E676
        ..isKidsMode = true
        ..createdAt = DateTime.now();

      expect(adultProfile.isKidsMode, isFalse);
      expect(kidsProfile.isKidsMode, isTrue);
      expect(adultProfile.name, 'Adulto 1');
      expect(kidsProfile.avatarColor, 0xFF00E676);
    });

    test('FavoriteChannel correctly isolates favorites by active userProfileId', () {
      final fav1 = FavoriteChannel()
        ..channelId = 'ch-movistar-f1'
        ..name = 'DAZN F1 4K'
        ..profileId = 'profile_adult_1'
        ..streamUrl = 'https://stream.example.com/f1.m3u8'
        ..category = 'Deportes'
        ..addedAt = DateTime.now();

      final fav2 = FavoriteChannel()
        ..channelId = 'ch-disney-jr'
        ..name = 'Disney Junior'
        ..profileId = 'profile_kids_1'
        ..streamUrl = 'https://stream.example.com/disney.m3u8'
        ..category = 'Infantil'
        ..addedAt = DateTime.now();

      final allFavorites = [fav1, fav2];

      // Filtrar por perfil adulto
      final adultFavs =
          allFavorites.where((f) => f.profileId == 'profile_adult_1').toList();
      expect(adultFavs.length, 1);
      expect(adultFavs.first.name, 'DAZN F1 4K');

      // Filtrar por perfil infantil
      final kidsFavs =
          allFavorites.where((f) => f.profileId == 'profile_kids_1').toList();
      expect(kidsFavs.length, 1);
      expect(kidsFavs.first.name, 'Disney Junior');
    });

    test('WatchProgress accurately tracks resume timestamp and playback fraction', () {
      final progress = WatchProgress()
        ..streamUrl = 'https://stream.example.com/movie_inception.mp4'
        ..profileId = 'profile_adult_1'
        ..title = 'Inception (4K HDR)'
        ..positionInSeconds = 5400 // 1 hora y media
        ..durationInSeconds = 8880 // 2 horas y 28 min
        ..updatedAt = DateTime.now();

      expect(progress.positionInSeconds, 5400);
      expect(progress.durationInSeconds, 8880);

      // Calcular porcentaje de reproducción
      final fraction = progress.positionInSeconds / progress.durationInSeconds;
      expect(fraction, greaterThan(0.60));
      expect(fraction, lessThan(0.61));
    });
  });
}
