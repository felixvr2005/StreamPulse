import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/services/stremio_hub_service.dart';
import '../../data/services/vod_remote_config_service.dart';
import '../../domain/services/vod_episode_normalizer.dart';
import '../../domain/services/vod_pre_flight_checker.dart';
import '../../domain/services/vod_server_circuit_breaker.dart';
import '../../domain/services/vod_source_orchestrator.dart';
import '../../domain/services/vod_source_ranker.dart';

final vodEpisodeNormalizerProvider = Provider<VodEpisodeNormalizer>((ref) {
  return const VodEpisodeNormalizer();
});

final vodPreFlightCheckerProvider = Provider<VodPreFlightChecker>((ref) {
  final dio = ref.watch(dioProvider);
  return VodPreFlightChecker(dio: dio);
});

final vodSourceRankerProvider = Provider<VodSourceRanker>((ref) {
  return const VodSourceRanker();
});

final vodSourceOrchestratorProvider = Provider<VodSourceOrchestrator>((ref) {
  final remoteConfigService = ref.watch(vodRemoteConfigServiceProvider);
  final preFlightChecker = ref.watch(vodPreFlightCheckerProvider);
  final episodeNormalizer = ref.watch(vodEpisodeNormalizerProvider);
  final sourceRanker = ref.watch(vodSourceRankerProvider);
  final stremioService = ref.watch(stremioHubServiceProvider);
  final circuitBreaker = ref.watch(vodServerCircuitBreakerProvider.notifier);

  return VodSourceOrchestrator(
    remoteConfigService: remoteConfigService,
    preFlightChecker: preFlightChecker,
    episodeNormalizer: episodeNormalizer,
    sourceRanker: sourceRanker,
    stremioHubService: stremioService,
    circuitBreaker: circuitBreaker,
  );
});
