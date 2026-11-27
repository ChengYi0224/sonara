import 'dart:math';

import '../../domain/entities/follower.dart';
import '../../domain/repositories/i_follower_repository.dart';

/// 後端 /followers 尚未上線時用來預覽介面的示範資料（固定亂數種子，每次一致）。
class DemoFollowerRepository implements IFollowerRepository {
  DemoFollowerRepository({DateTime? now}) : _now = now ?? DateTime.now() {
    _seed();
  }

  final DateTime _now;
  final List<FollowerSnapshot> _snapshots = [];
  final List<FollowerChange> _changes = [];
  int _count = 0;

  static const _handles = [
    ('mia.chen', 'Mia Chen'),
    ('yuhsuan_ll', '宇萱'),
    ('kevin.film', 'Kevin Lin'),
    ('hsiao.bakes', '小烘焙日記'),
    ('run_with_ting', '婷 🏃‍♀️'),
    ('zoe_travels', 'Zoe'),
    ('ah.wei_', '阿偉'),
    ('iris.draws', 'Iris 插畫'),
    ('leo.codes', 'Leo'),
    ('coffee.nerd.tw', 'Coffee Nerd'),
    ('chloe.wu', 'Chloe Wu'),
    ('jj_music', 'JJ'),
    ('daily.plant', '植物日常'),
    ('sam.huang', 'Sam Huang'),
    ('nini_0921', 'Nini'),
    ('tpe.foodie', '台北吃什麼'),
    ('hank.photo', 'Hank'),
    ('amber_ly', 'Amber'),
    ('bobo.cat', '波波貓'),
    ('eric_tsai', 'Eric Tsai'),
    ('grace.yoga', 'Grace'),
    ('vivi.style', 'Vivi'),
  ];

  void _seed() {
    final rng = Random(224);
    var count = 1180;
    var handleIndex = 0;
    for (var i = 20; i >= 0; i--) {
      final takenAt = _now.subtract(Duration(days: i * 2, hours: rng.nextInt(6)));
      final gained = rng.nextInt(9);
      final lost = rng.nextInt(i < 6 ? 5 : 3);
      count += gained - lost;
      _snapshots.add(FollowerSnapshot(
        id: 21 - i,
        takenAt: takenAt,
        followerCount: count,
        gained: gained,
        lost: lost,
      ));

      // 只為最近幾次快照產生具名的變動，數量與彙總對得上即可
      if (i <= 8) {
        for (var k = 0; k < lost; k++) {
          final h = _handles[handleIndex++ % _handles.length];
          _changes.add(FollowerChange(
            igUserId: 'demo_${h.$1}',
            username: h.$1,
            fullName: h.$2,
            type: FollowerChangeType.lost,
            detectedAt: takenAt.subtract(Duration(minutes: rng.nextInt(90))),
            firstSeenAt: takenAt.subtract(Duration(days: 20 + rng.nextInt(600))),
            isFollowingBack: rng.nextInt(3) != 0,
          ));
        }
        for (var k = 0; k < min(gained, 3); k++) {
          final h = _handles[handleIndex++ % _handles.length];
          _changes.add(FollowerChange(
            igUserId: 'demo_${h.$1}',
            username: h.$1,
            fullName: h.$2,
            type: FollowerChangeType.gained,
            detectedAt: takenAt.subtract(Duration(minutes: rng.nextInt(90))),
            firstSeenAt: takenAt,
            isFollowingBack: rng.nextBool(),
          ));
        }
      }
    }
    _count = count;
  }

  Future<void> _latency() => Future.delayed(const Duration(milliseconds: 450));

  @override
  Future<FollowerOverview> getOverview() async {
    await _latency();
    return FollowerOverview(
      followerCount: _count,
      followingCount: 642,
      lastSnapshotAt: _snapshots.last.takenAt,
      autoScanHours: 12,
      snapshots: List.unmodifiable(_snapshots),
    );
  }

  @override
  Future<List<FollowerChange>> getChanges({FollowerChangeType? type}) async {
    await _latency();
    final list = type == null
        ? _changes
        : _changes.where((c) => c.type == type).toList();
    return List.of(list)..sort((a, b) => b.detectedAt.compareTo(a.detectedAt));
  }

  @override
  Future<FollowerSnapshot> takeSnapshot() async {
    await Future.delayed(const Duration(milliseconds: 1400));
    final now = DateTime.now();
    const h = ('nora.reads', 'Nora');
    _changes.add(FollowerChange(
      igUserId: 'demo_${h.$1}',
      username: h.$1,
      fullName: h.$2,
      type: FollowerChangeType.lost,
      detectedAt: now,
      firstSeenAt: now.subtract(const Duration(days: 214)),
      isFollowingBack: true,
    ));
    _count += 1;
    final snap = FollowerSnapshot(
      id: _snapshots.last.id + 1,
      takenAt: now,
      followerCount: _count,
      gained: 2,
      lost: 1,
    );
    _snapshots.add(snap);
    return snap;
  }
}
