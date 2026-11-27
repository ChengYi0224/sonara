import '../../core/error/exceptions.dart';
import '../../core/network/api_client.dart';
import '../../domain/entities/follower.dart';
import '../../domain/repositories/i_follower_repository.dart';

class FollowerRepository implements IFollowerRepository {
  final ApiClient apiClient;

  /// 掃描中每隔多久問一次後端。
  final Duration pollInterval;

  /// 等超過這個時間就不等了，掃描仍會在後端繼續。
  final Duration maxWait;

  const FollowerRepository({
    required this.apiClient,
    this.pollInterval = const Duration(seconds: 3),
    this.maxWait = const Duration(minutes: 15),
  });

  @override
  Future<FollowerOverview> getOverview() async =>
      (await apiClient.getFollowerOverview()).toDomain();

  @override
  Future<List<FollowerChange>> getChanges({FollowerChangeType? type}) async {
    final models = await apiClient.getFollowerChanges(type: type?.name);
    return models.map((m) => m.toDomain()).toList();
  }

  /// 帳號多的話掃描要一兩分鐘，超過一個請求能等的時間，
  /// 所以後端在背景掃描，這裡每隔幾秒問一次，掃完回傳最新的快照。
  @override
  Future<FollowerSnapshot> takeSnapshot() async {
    await apiClient.startFollowerScan();
    final deadline = DateTime.now().add(maxWait);
    while (true) {
      await Future<void>.delayed(pollInterval);
      final overview = await apiClient.getFollowerOverview();
      if (overview.scanning) {
        if (DateTime.now().isAfter(deadline)) {
          throw const ServerException(message: '掃描比平常久，晚點下拉重新整理看看結果');
        }
        continue;
      }
      final error = overview.scanError;
      if (error != null && error.isNotEmpty) {
        throw ServerException(message: error);
      }
      final snapshots = overview.toDomain().snapshots;
      if (snapshots.isEmpty) {
        throw const ServerException(message: '掃描失敗，請稍後再試');
      }
      return snapshots.last;
    }
  }
}
