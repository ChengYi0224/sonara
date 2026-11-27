import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/follower.dart';

part 'follower_model.g.dart';

// 對應 bestieAI 的 /followers 端點，契約見 docs/followers-api.md。

@JsonSerializable()
class FollowerSnapshotModel {
  final int id;

  @JsonKey(name: 'taken_at')
  final DateTime takenAt;

  @JsonKey(name: 'follower_count')
  final int followerCount;

  @JsonKey(defaultValue: 0)
  final int gained;

  @JsonKey(defaultValue: 0)
  final int lost;

  const FollowerSnapshotModel({
    required this.id,
    required this.takenAt,
    required this.followerCount,
    this.gained = 0,
    this.lost = 0,
  });

  factory FollowerSnapshotModel.fromJson(Map<String, dynamic> json) =>
      _$FollowerSnapshotModelFromJson(json);

  Map<String, dynamic> toJson() => _$FollowerSnapshotModelToJson(this);

  FollowerSnapshot toDomain() => FollowerSnapshot(
        id: id,
        takenAt: takenAt,
        followerCount: followerCount,
        gained: gained,
        lost: lost,
      );
}

@JsonSerializable()
class FollowerOverviewModel {
  @JsonKey(name: 'follower_count')
  final int? followerCount;

  @JsonKey(name: 'following_count')
  final int? followingCount;

  @JsonKey(name: 'last_snapshot_at')
  final DateTime? lastSnapshotAt;

  @JsonKey(defaultValue: <FollowerSnapshotModel>[])
  final List<FollowerSnapshotModel> snapshots;

  /// 自動掃描間隔（小時），後端關閉自動掃描時為 null。
  @JsonKey(name: 'auto_scan_hours')
  final int? autoScanHours;

  /// 背景掃描還在進行。
  @JsonKey(defaultValue: false)
  final bool scanning;

  /// 上一次手動掃描失敗的原因。
  @JsonKey(name: 'scan_error')
  final String? scanError;

  const FollowerOverviewModel({
    this.followerCount,
    this.followingCount,
    this.lastSnapshotAt,
    required this.snapshots,
    this.autoScanHours,
    this.scanning = false,
    this.scanError,
  });

  factory FollowerOverviewModel.fromJson(Map<String, dynamic> json) =>
      _$FollowerOverviewModelFromJson(json);

  Map<String, dynamic> toJson() => _$FollowerOverviewModelToJson(this);

  FollowerOverview toDomain() => FollowerOverview(
        followerCount: followerCount,
        followingCount: followingCount,
        lastSnapshotAt: lastSnapshotAt,
        autoScanHours: autoScanHours,
        snapshots: snapshots.map((s) => s.toDomain()).toList()
          ..sort((a, b) => a.takenAt.compareTo(b.takenAt)),
      );
}

@JsonSerializable()
class FollowerChangeModel {
  @JsonKey(name: 'ig_user_id')
  final String igUserId;

  final String username;

  @JsonKey(name: 'full_name')
  final String? fullName;

  @JsonKey(name: 'profile_pic_url')
  final String? profilePicUrl;

  /// "lost" | "gained"
  final String type;

  @JsonKey(name: 'detected_at')
  final DateTime detectedAt;

  @JsonKey(name: 'first_seen_at')
  final DateTime? firstSeenAt;

  @JsonKey(name: 'is_following_back')
  final bool? isFollowingBack;

  const FollowerChangeModel({
    required this.igUserId,
    required this.username,
    this.fullName,
    this.profilePicUrl,
    required this.type,
    required this.detectedAt,
    this.firstSeenAt,
    this.isFollowingBack,
  });

  factory FollowerChangeModel.fromJson(Map<String, dynamic> json) =>
      _$FollowerChangeModelFromJson(json);

  Map<String, dynamic> toJson() => _$FollowerChangeModelToJson(this);

  FollowerChange toDomain() => FollowerChange(
        igUserId: igUserId,
        username: username,
        fullName: fullName,
        profilePicUrl: profilePicUrl,
        type: type == 'gained'
            ? FollowerChangeType.gained
            : FollowerChangeType.lost,
        detectedAt: detectedAt,
        firstSeenAt: firstSeenAt,
        isFollowingBack: isFollowingBack,
      );
}
