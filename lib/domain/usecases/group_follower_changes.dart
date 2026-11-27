import '../entities/follower.dart';

class FollowerDayGroup {
  final DateTime day;
  final List<FollowerChange> items;

  const FollowerDayGroup({required this.day, required this.items});
}

/// 篩選並依「偵測日期」分組 follower 變動，最新的日期在前。
class GroupFollowerChanges {
  const GroupFollowerChanges();

  List<FollowerDayGroup> call(
    List<FollowerChange> changes, {
    required FollowerChangeType type,
    bool onlyFollowingBack = false,
    String query = '',
  }) {
    final q = query.trim().toLowerCase();
    final filtered = changes.where((c) {
      if (c.type != type) return false;
      if (onlyFollowingBack && c.isFollowingBack != true) return false;
      if (q.isEmpty) return true;
      return c.username.toLowerCase().contains(q) ||
          (c.fullName?.toLowerCase().contains(q) ?? false);
    }).toList()
      ..sort((a, b) => b.detectedAt.compareTo(a.detectedAt));

    final groups = <FollowerDayGroup>[];
    for (final change in filtered) {
      final local = change.detectedAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      if (groups.isEmpty || groups.last.day != day) {
        groups.add(FollowerDayGroup(day: day, items: [change]));
      } else {
        groups.last.items.add(change);
      }
    }
    return groups;
  }
}
