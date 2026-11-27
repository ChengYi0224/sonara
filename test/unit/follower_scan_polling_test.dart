import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/core/error/exceptions.dart';
import 'package:sonara/core/network/api_client.dart';
import 'package:sonara/data/models/follower_model.dart';
import 'package:sonara/data/repositories/follower_repository.dart';

/// 依序回傳預先排好的總覽，模擬後端背景掃描的進度。
class _FakeApi implements ApiClient {
  _FakeApi(this.overviews);

  final List<FollowerOverviewModel> overviews;
  int started = 0;

  @override
  Future<void> startFollowerScan() async => started++;

  @override
  Future<FollowerOverviewModel> getFollowerOverview() async => overviews.removeAt(0);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

FollowerSnapshotModel _snap(int id, int count) => FollowerSnapshotModel(
      id: id,
      takenAt: DateTime(2026, 11, 20, 20, id),
      followerCount: count,
      lost: 1,
    );

FollowerRepository _repo(_FakeApi api) =>
    FollowerRepository(apiClient: api, pollInterval: Duration.zero);

void main() {
  test('掃描中會一直等，掃完回傳最新快照', () async {
    final api = _FakeApi([
      FollowerOverviewModel(snapshots: [_snap(1, 10)], scanning: true),
      FollowerOverviewModel(snapshots: [_snap(1, 10)], scanning: true),
      FollowerOverviewModel(snapshots: [_snap(2, 9), _snap(1, 10)]),
    ]);

    final snap = await _repo(api).takeSnapshot();

    expect(api.started, 1);
    expect(snap.id, 2);
    expect(snap.followerCount, 9);
    expect(api.overviews, isEmpty);
  });

  test('背景掃描失敗時把後端的原因丟出來', () async {
    final api = _FakeApi([
      const FollowerOverviewModel(snapshots: [], scanError: '掃描失敗，請稍後再試'),
    ]);

    expect(
      _repo(api).takeSnapshot(),
      throwsA(isA<ServerException>().having((e) => e.message, 'message', '掃描失敗，請稍後再試')),
    );
  });
}
