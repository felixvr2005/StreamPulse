import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:iptv_stream_app/features/sync/domain/entities/catalog_sync_result.dart';
import 'package:iptv_stream_app/features/sync/domain/services/catalog_sync_engine.dart';
import 'package:iptv_stream_app/features/sync/presentation/models/catalog_sync_state.dart';
import 'package:iptv_stream_app/features/sync/presentation/providers/catalog_sync_providers.dart';

class MockCatalogSyncEngine extends Mock implements CatalogSyncEngine {}

void main() {
  late MockCatalogSyncEngine mockEngine;
  late StreamController<CatalogSyncState> stateController;

  setUp(() {
    mockEngine = MockCatalogSyncEngine();
    stateController = StreamController<CatalogSyncState>.broadcast();

    when(() => mockEngine.stateStream).thenAnswer((_) => stateController.stream);
    when(() => mockEngine.currentState).thenReturn(CatalogSyncState.initial());
  });

  tearDown(() {
    stateController.close();
  });

  group('CatalogSyncNotifierProvider', () {
    test('initial state matches engine currentState', () {
      final container = ProviderContainer(
        overrides: [
          catalogSyncEngineProvider.overrideWithValue(mockEngine),
        ],
      );
      addTearDown(container.dispose);

      final state = container.read(catalogSyncNotifierProvider);
      expect(state.status, SyncEngineStatus.idle);
      expect(state.totalItemsIndexed, 0);
    });

    test('forceFullSync triggers syncAll with forceRefresh: true', () async {
      when(() => mockEngine.syncAll(forceRefresh: true)).thenAnswer((_) async {
        final completedState = const CatalogSyncState(
          status: SyncEngineStatus.completed,
          totalItemsIndexed: 42,
        );
        stateController.add(completedState);
        return completedState;
      });

      final container = ProviderContainer(
        overrides: [
          catalogSyncEngineProvider.overrideWithValue(mockEngine),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(catalogSyncNotifierProvider.notifier);
      await notifier.forceFullSync();

      verify(() => mockEngine.syncAll(forceRefresh: true)).called(1);
      expect(container.read(catalogSyncNotifierProvider).totalItemsIndexed, 42);
      expect(container.read(catalogSyncNotifierProvider).status, SyncEngineStatus.completed);
    });

    test('syncPlatform delegates to engine.syncPlatform', () async {
      when(() => mockEngine.syncPlatform('netflix', forceRefresh: false)).thenAnswer(
        (_) async => CatalogSyncResult.success(platformId: 'netflix', items: const []),
      );

      final container = ProviderContainer(
        overrides: [
          catalogSyncEngineProvider.overrideWithValue(mockEngine),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(catalogSyncNotifierProvider.notifier);
      final result = await notifier.syncPlatform('netflix');

      expect(result.isSuccess, isTrue);
      verify(() => mockEngine.syncPlatform('netflix', forceRefresh: false)).called(1);
    });
  });
}
