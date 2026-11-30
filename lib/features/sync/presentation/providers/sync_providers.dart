import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/isar_service.dart';
import '../../data/services/cloud_sync_service.dart';
import '../../data/services/sync_socket_client.dart';
import '../../domain/entities/sync_device.dart';

final cloudSyncServiceProvider = Provider<CloudSyncService>((ref) {
  final isar = ref.watch(isarProvider);
  final service = CloudSyncService(ref: ref, isar: isar);
  ref.onDispose(() => service.dispose());
  return service;
});

final syncModeProvider = StreamProvider<CloudSyncMode>((ref) {
  final service = ref.watch(cloudSyncServiceProvider);
  return service.onModeChanged;
});

final syncConnectedDevicesProvider = StreamProvider<List<SyncDevice>>((ref) {
  final service = ref.watch(cloudSyncServiceProvider);
  return service.onConnectedDevicesChanged;
});

final activeHandoffStateProvider = StreamProvider<ActiveHandoffState?>((ref) {
  final service = ref.watch(cloudSyncServiceProvider);
  return service.onHandoffChanged;
});

final syncClientStatusProvider = StreamProvider<SyncClientStatus>((ref) {
  final service = ref.watch(cloudSyncServiceProvider);
  return service.client.onStatusChanged;
});
