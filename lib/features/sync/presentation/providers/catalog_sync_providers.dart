import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/architecture/swr/swr_cache_manager.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/isar_service.dart';
import '../../../iptv/presentation/providers/iptv_providers.dart';
import '../../../vod/data/services/cinema_catalog_service.dart';
import '../../../vod/data/services/platform_catalog_service.dart';
import '../../../vod/domain/entities/platform_badge.dart';
import '../../data/adapters/cinema_catalog_adapter.dart';
import '../../data/adapters/iptv_epg_catalog_adapter.dart';
import '../../data/adapters/sports_dazn_catalog_adapter.dart';
import '../../data/adapters/vod_catalog_adapter.dart';
import '../../data/repositories/catalog_sync_repository_impl.dart';
import '../../data/services/lru_storage_cleaner.dart';
import '../../domain/entities/catalog_remote_config.dart';
import '../../domain/entities/catalog_sync_result.dart';
import '../../domain/entities/catalog_sync_state.dart';
import '../../domain/repositories/i_catalog_sync_repository.dart';
import '../../domain/services/catalog_registry.dart';
import '../../domain/services/catalog_sync_engine.dart';
import '../controllers/smart_sync_scheduler.dart';

final catalogRemoteConfigProvider =
    Provider<CatalogRemoteConfig>((ref) => const CatalogRemoteConfig.defaults());

final catalogSyncRepositoryProvider = Provider<ICatalogSyncRepository>((ref) {
  final cacheManager = ref.watch(swrCacheManagerProvider);
  dynamic isar;
  try {
    isar = ref.watch(isarProvider);
  } catch (_) {}
  return CatalogSyncRepositoryImpl(cacheManager: cacheManager, isar: isar);
});

final lruStorageCleanerProvider = Provider<LruStorageCleaner>((ref) {
  final repository = ref.watch(catalogSyncRepositoryProvider);
  dynamic isar;
  try {
    isar = ref.watch(isarProvider);
  } catch (_) {}
  return LruStorageCleaner(repository: repository, isar: isar);
});

final catalogRegistryProvider = Provider<CatalogRegistry>((ref) {
  final vodService = ref.watch(platformCatalogServiceProvider);
  final cinemaService = ref.watch(cinemaCatalogServiceProvider);
  final iptvRepo = ref.watch(iptvRepositoryProvider);

  return CatalogRegistry(adapters: [
    VodCatalogAdapter(service: vodService, platform: PlatformBadge.netflix),
    VodCatalogAdapter(service: vodService, platform: PlatformBadge.primeVideo),
    VodCatalogAdapter(service: vodService, platform: PlatformBadge.disneyPlus),
    CinemaCatalogAdapter(service: cinemaService),
    IptvEpgCatalogAdapter(repository: iptvRepo),
    SportsDaznCatalogAdapter(),
  ]);
});

final catalogSyncEngineProvider = Provider<CatalogSyncEngine>((ref) {
  final registry = ref.watch(catalogRegistryProvider);
  final repository = ref.watch(catalogSyncRepositoryProvider);
  final connectivity = ref.watch(networkConnectivityServiceProvider);
  final config = ref.watch(catalogRemoteConfigProvider);
  final cleaner = ref.watch(lruStorageCleanerProvider);

  final engine = CatalogSyncEngine(
    registry: registry,
    repository: repository,
    connectivityService: connectivity,
    config: config,
    onPostSyncClean: () => cleaner.cleanToLimit(targetMaxMb: config.maxDatabaseMb),
  );

  ref.onDispose(() => engine.dispose());
  return engine;
});

final smartSyncSchedulerProvider = Provider<SmartSyncScheduler>((ref) {
  final engine = ref.watch(catalogSyncEngineProvider);
  final connectivity = ref.watch(networkConnectivityServiceProvider);
  final config = ref.watch(catalogRemoteConfigProvider);

  final scheduler = SmartSyncScheduler(
    engine: engine,
    connectivityService: connectivity,
    config: config,
  );
  scheduler.start();
  ref.onDispose(() => scheduler.stop());
  return scheduler;
});

class CatalogSyncNotifier extends Notifier<CatalogSyncState> {
  StreamSubscription<CatalogSyncState>? _subscription;

  @override
  CatalogSyncState build() {
    final engine = ref.watch(catalogSyncEngineProvider);

    _subscription?.cancel();
    _subscription = engine.stateStream.listen((newState) {
      state = newState;
    });

    ref.onDispose(() {
      _subscription?.cancel();
    });

    return engine.currentState;
  }

  Future<void> forceFullSync() async {
    final engine = ref.read(catalogSyncEngineProvider);
    await engine.syncAll(forceRefresh: true);
  }

  Future<CatalogSyncResult> syncPlatform(
    String platformId, {
    bool forceRefresh = false,
  }) async {
    final engine = ref.read(catalogSyncEngineProvider);
    return engine.syncPlatform(platformId, forceRefresh: forceRefresh);
  }
}

final catalogSyncNotifierProvider =
    NotifierProvider<CatalogSyncNotifier, CatalogSyncState>(CatalogSyncNotifier.new);
