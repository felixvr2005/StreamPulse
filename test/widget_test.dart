import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iptv_stream_app/core/theme/app_theme.dart';
import 'package:iptv_stream_app/features/favorites/data/models/favorite_channel.dart';
import 'package:iptv_stream_app/features/favorites/presentation/providers/favorites_providers.dart';
import 'package:iptv_stream_app/features/home/presentation/screens/home_screen.dart';
import 'package:iptv_stream_app/features/iptv/domain/entities/channel_entity.dart';
import 'package:iptv_stream_app/features/iptv/presentation/providers/epg_providers.dart';
import 'package:iptv_stream_app/features/profiles/data/models/user_profile.dart';
import 'package:iptv_stream_app/features/profiles/presentation/providers/profile_providers.dart';
import 'package:iptv_stream_app/features/profiles/presentation/screens/profile_selection_screen.dart';
import 'package:iptv_stream_app/features/vod/data/services/platform_catalog_service.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/media_entity.dart';
import 'package:iptv_stream_app/features/vod/domain/entities/platform_badge.dart';

void main() {
  testWidgets('ProfileSelectionScreen renders Netflix-style profile picker',
      (WidgetTester tester) async {
    final mockProfile = UserProfile()
      ..profileId = 'test-1'
      ..name = 'Felix'
      ..avatarColor = 0xFFE50914
      ..isKidsMode = false
      ..createdAt = DateTime.now();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profilesProvider.overrideWith(
            () => _MockProfilesNotifier([mockProfile]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const ProfileSelectionScreen(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('¿Quién está viendo ahora?'), findsOneWidget);
    expect(find.text('Felix'), findsOneWidget);
    expect(find.text('STREAMPULSE'), findsOneWidget);
  });

  testWidgets('HomeScreen displays channels and hero banner when data is loaded',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final mockChannels = {
      'Deportes': [
        const ChannelEntity(
          id: '1',
          name: 'LaLiga TV',
          urlStream: 'https://example.com/live.m3u8',
          category: 'Deportes',
        ),
      ],
    };

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          enrichedGroupedChannelsProvider
              .overrideWith((ref) => AsyncValue.data(mockChannels)),
          liveSportsEventsProvider
              .overrideWith((ref) => const AsyncValue.data([])),
          favoritesProvider.overrideWith(
            () => _MockFavoritesNotifier(),
          ),
          for (final p in PlatformBadge.values)
            livePlatformCatalogProvider(p).overrideWith((ref) async => const <MediaEntity>[]),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const HomeScreen(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('STREAMPULSE'), findsOneWidget);
    expect(find.text('Deportes'), findsWidgets);
    expect(find.text('LaLiga TV'), findsWidgets);
  });
}

class _MockProfilesNotifier extends ProfilesNotifier {
  final List<UserProfile> _initial;
  _MockProfilesNotifier(this._initial);

  @override
  Future<List<UserProfile>> build() async => _initial;
}

class _MockFavoritesNotifier extends FavoritesNotifier {
  @override
  Future<List<FavoriteChannel>> build() async => [];
}
