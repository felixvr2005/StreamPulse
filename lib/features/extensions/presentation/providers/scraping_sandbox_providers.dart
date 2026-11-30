import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../application/scraping_sandbox_coordinator.dart';
import '../../data/repositories/scraping_sandbox_repository_impl.dart';
import '../../domain/repositories/scraping_sandbox_partition.dart';

/// Proveedor para la partición de sandbox de scraping
final scrapingSandboxRepositoryProvider = Provider<ScrapingSandboxPartition>((ref) {
  final dio = ref.watch(dioProvider);
  return ScrapingSandboxRepositoryImpl(dio: dio);
});

/// Proveedor para el coordinador del playground de scraping
final scrapingPlaygroundCoordinatorProvider =
    NotifierProvider<ScrapingSandboxCoordinator, ScrapingPlaygroundState>(
  ScrapingSandboxCoordinator.new,
);
