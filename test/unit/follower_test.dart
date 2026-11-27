import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/data/models/follower_model.dart';
import 'package:sonara/data/repositories/demo_follower_repository.dart';
import 'package:sonara/domain/entities/follower.dart';
import 'package:sonara/domain/usecases/group_follower_changes.dart';

FollowerChange _change(
  String username,
  DateTime at, {
  FollowerChangeType type = FollowerChangeType.lost,
  bool? followingBack,
  String? fullName,
}) =>
    FollowerChange(
      igUserId: username,
      username: username,
      fullName: fullName,
      type: type,
      detectedAt: at,
      isFollowingBack: followingBack,
    );

void main() {
  group('GroupFollowerChanges', () {
    const group = GroupFollowerChanges();
    final day1 = DateTime(2026, 9, 28, 10);
    final day2 = DateTime(2026, 9, 30, 9);
    final changes = [
      _change('amy', day1, followingBack: true),
      _change('bob', day2, followingBack: false, fullName: 'Bobby Tsai'),
      _change('cat', day2.add(const Duration(hours: 3)), followingBack: true),
      _change('dan', day2, type: FollowerChangeType.gained),
    ];

    test('groups by day, newest day and newest item first', () {
      final groups = group(changes, type: FollowerChangeType.lost);
      expect(groups.length, 2);
      expect(groups[0].day, DateTime(2026, 9, 30));
      expect(groups[0].items.map((c) => c.username), ['cat', 'bob']);
      expect(groups[1].items.single.username, 'amy');
    });

    test('filters by type', () {
      final groups = group(changes, type: FollowerChangeType.gained);
      expect(groups.expand((g) => g.items).map((c) => c.username), ['dan']);
    });

    test('onlyFollowingBack keeps people you still follow', () {
      final groups = group(
        changes,
        type: FollowerChangeType.lost,
        onlyFollowingBack: true,
      );
      expect(
        groups.expand((g) => g.items).map((c) => c.username).toSet(),
        {'amy', 'cat'},
      );
    });

    test('query matches username or full name, case-insensitive', () {
      final groups = group(changes, type: FollowerChangeType.lost, query: 'TSAI');
      expect(groups.single.items.single.username, 'bob');
    });
  });

  group('FollowerOverview.totalsWithin', () {
    test('sums gained / lost of snapshots inside the window', () {
      final now = DateTime(2026, 10, 1);
      final overview = FollowerOverview(snapshots: [
        FollowerSnapshot(
          id: 1,
          takenAt: now.subtract(const Duration(days: 40)),
          followerCount: 100,
          gained: 50,
          lost: 50,
        ),
        FollowerSnapshot(
          id: 2,
          takenAt: now.subtract(const Duration(days: 3)),
          followerCount: 102,
          gained: 5,
          lost: 3,
        ),
      ]);
      final totals = overview.totalsWithin(30, now: now);
      expect(totals.gained, 5);
      expect(totals.lost, 3);
    });
  });

  group('FollowerChangeModel', () {
    test('parses proposed API payload', () {
      final model = FollowerChangeModel.fromJson({
        'ig_user_id': '123',
        'username': 'mia.chen',
        'full_name': 'Mia',
        'profile_pic_url': null,
        'type': 'lost',
        'detected_at': '2026-09-30T08:00:00Z',
        'first_seen_at': '2025-09-30T08:00:00Z',
        'is_following_back': true,
      });
      final change = model.toDomain();
      expect(change.type, FollowerChangeType.lost);
      expect(change.followedFor!.inDays, 365);
      expect(change.isFollowingBack, isTrue);
    });

    test('overview snapshots are sorted oldest first', () {
      final overview = FollowerOverviewModel.fromJson({
        'follower_count': 10,
        'snapshots': [
          {'id': 2, 'taken_at': '2026-09-30T00:00:00Z', 'follower_count': 10},
          {'id': 1, 'taken_at': '2026-09-01T00:00:00Z', 'follower_count': 8},
        ],
      }).toDomain();
      expect(overview.snapshots.map((s) => s.id), [1, 2]);
    });
  });

  group('DemoFollowerRepository', () {
    test('scan adds a snapshot and a new lost change', () async {
      final repo = DemoFollowerRepository(now: DateTime(2026, 10, 1));
      final before = await repo.getOverview();
      final lostBefore = await repo.getChanges(type: FollowerChangeType.lost);

      await repo.takeSnapshot();

      final after = await repo.getOverview();
      final lostAfter = await repo.getChanges(type: FollowerChangeType.lost);
      expect(after.snapshots.length, before.snapshots.length + 1);
      expect(lostAfter.length, lostBefore.length + 1);
    });
  });
}
