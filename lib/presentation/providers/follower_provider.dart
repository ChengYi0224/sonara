import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/demo_follower_repository.dart';
import '../../data/repositories/follower_repository.dart';
import '../../domain/entities/follower.dart';
import '../../domain/repositories/i_follower_repository.dart';
import '../../domain/usecases/group_follower_changes.dart';
import 'core_providers.dart';

/// 可用 `--dart-define=FOLLOWER_DEMO=true` 直接以示範資料啟動。
const _demoByDefault = bool.fromEnvironment('FOLLOWER_DEMO');

final followerDemoModeProvider = StateProvider<bool>((ref) => _demoByDefault);

final followerRepositoryProvider = Provider<IFollowerRepository>((ref) {
  if (ref.watch(followerDemoModeProvider)) {
    return DemoFollowerRepository();
  }
  return FollowerRepository(apiClient: ref.watch(apiClientProvider));
});

final followerOverviewProvider = FutureProvider.autoDispose<FollowerOverview>((ref) {
  return ref.watch(followerRepositoryProvider).getOverview();
});

final followerChangesProvider =
    FutureProvider.autoDispose<List<FollowerChange>>((ref) {
  return ref.watch(followerRepositoryProvider).getChanges();
});

final followerTabProvider =
    StateProvider<FollowerChangeType>((ref) => FollowerChangeType.lost);

final followerOnlyMutualProvider = StateProvider<bool>((ref) => false);

final followerSearchProvider = StateProvider<String>((ref) => '');

final groupedFollowerChangesProvider =
    Provider.autoDispose<AsyncValue<List<FollowerDayGroup>>>((ref) {
  final type = ref.watch(followerTabProvider);
  final onlyMutual = ref.watch(followerOnlyMutualProvider);
  final query = ref.watch(followerSearchProvider);
  return ref.watch(followerChangesProvider).whenData(
        (changes) => const GroupFollowerChanges()(
          changes,
          type: type,
          onlyFollowingBack: type == FollowerChangeType.lost && onlyMutual,
          query: query,
        ),
      );
});

/// 「立即掃描」按鈕的執行狀態。
class FollowerScanNotifier extends StateNotifier<AsyncValue<FollowerSnapshot?>> {
  FollowerScanNotifier(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  Future<FollowerSnapshot?> scan() async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    try {
      final snap = await _ref.read(followerRepositoryProvider).takeSnapshot();
      state = AsyncData(snap);
      _ref.invalidate(followerOverviewProvider);
      _ref.invalidate(followerChangesProvider);
      return snap;
    } catch (e, st) {
      state = AsyncError(e, st);
      return null;
    }
  }
}

final followerScanProvider =
    StateNotifierProvider<FollowerScanNotifier, AsyncValue<FollowerSnapshot?>>(
  (ref) {
    ref.watch(followerRepositoryProvider);
    return FollowerScanNotifier(ref);
  },
);
