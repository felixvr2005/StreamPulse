import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iptv_stream_app/features/vod/presentation/providers/vod_orchestrator_providers.dart';

void main() {
  test('vod_orchestrator_providers instantiate correctly within ProviderContainer', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final normalizer = container.read(vodEpisodeNormalizerProvider);
    expect(normalizer, isNotNull);

    final preFlight = container.read(vodPreFlightCheckerProvider);
    expect(preFlight, isNotNull);

    final ranker = container.read(vodSourceRankerProvider);
    expect(ranker, isNotNull);

    final orchestrator = container.read(vodSourceOrchestratorProvider);
    expect(orchestrator, isNotNull);
  });
}
