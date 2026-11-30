import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'swr_executor.dart';

export 'swr_cache_manager.dart';
export 'swr_executor.dart';
export 'swr_state.dart';

final swrExecutorProvider = Provider<SwrExecutor>((ref) {
  return const SwrExecutor();
});
