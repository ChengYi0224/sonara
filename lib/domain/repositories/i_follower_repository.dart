import '../entities/follower.dart';

abstract class IFollowerRepository {
  Future<FollowerOverview> getOverview();

  Future<List<FollowerChange>> getChanges({FollowerChangeType? type});

  /// 抓取一次最新 follower 名單並與上一份比對。
  Future<FollowerSnapshot> takeSnapshot();
}
