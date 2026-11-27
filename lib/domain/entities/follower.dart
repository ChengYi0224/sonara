enum FollowerChangeType { lost, gained }

/// 一次 follower 快照的彙總（用於趨勢圖）。
class FollowerSnapshot {
  final int id;
  final DateTime takenAt;
  final int followerCount;
  final int gained;
  final int lost;

  const FollowerSnapshot({
    required this.id,
    required this.takenAt,
    required this.followerCount,
    this.gained = 0,
    this.lost = 0,
  });
}

/// 退追 / 新追蹤事件：比對相鄰兩次快照得到。
class FollowerChange {
  final String igUserId;
  final String username;
  final String? fullName;
  final String? profilePicUrl;
  final FollowerChangeType type;
  final DateTime detectedAt;

  /// 第一次在快照中看到對方追蹤你的時間（可用來算「追蹤了多久」）。
  final DateTime? firstSeenAt;

  /// 你目前是否仍追蹤對方 —— 退追名單裡最值得注意的一群。
  final bool? isFollowingBack;

  const FollowerChange({
    required this.igUserId,
    required this.username,
    this.fullName,
    this.profilePicUrl,
    required this.type,
    required this.detectedAt,
    this.firstSeenAt,
    this.isFollowingBack,
  });

  Duration? get followedFor =>
      firstSeenAt == null ? null : detectedAt.difference(firstSeenAt!);

  String get displayName =>
      fullName?.isNotEmpty == true ? fullName! : username;
}

class FollowerOverview {
  final int? followerCount;
  final int? followingCount;
  final DateTime? lastSnapshotAt;
  final List<FollowerSnapshot> snapshots;

  /// 後端每隔幾小時自動掃描一次；null 代表沒有開自動掃描。
  final int? autoScanHours;

  const FollowerOverview({
    this.followerCount,
    this.followingCount,
    this.lastSnapshotAt,
    this.snapshots = const [],
    this.autoScanHours,
  });

  bool get hasBaseline => snapshots.isNotEmpty;

  /// 最近 [days] 天內的增減總和。
  ({int gained, int lost}) totalsWithin(int days, {DateTime? now}) {
    final cutoff = (now ?? DateTime.now()).subtract(Duration(days: days));
    var gained = 0;
    var lost = 0;
    for (final s in snapshots) {
      if (s.takenAt.isAfter(cutoff)) {
        gained += s.gained;
        lost += s.lost;
      }
    }
    return (gained: gained, lost: lost);
  }
}
