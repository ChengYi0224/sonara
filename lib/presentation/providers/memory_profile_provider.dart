import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/memory_profile_repository.dart';
import '../../domain/entities/memory_profile.dart';
import '../../domain/repositories/i_memory_profile_repository.dart';
import 'core_providers.dart';

final memoryProfileRepositoryProvider = Provider<IMemoryProfileRepository>((ref) {
  return MemoryProfileRepository(apiClient: ref.watch(apiClientProvider));
});

final memoryProfileProvider = FutureProvider.autoDispose<MemoryProfile>((ref) {
  return ref.watch(memoryProfileRepositoryProvider).getProfile();
});
