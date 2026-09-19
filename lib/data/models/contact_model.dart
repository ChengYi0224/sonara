import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/contact.dart';

part 'contact_model.g.dart';

@JsonSerializable()
class ContactModel {
  final int id;

  @JsonKey(name: 'ig_account_id')
  final String igAccountId;

  @JsonKey(name: 'display_name')
  final String? displayName;

  final String? nickname;

  @JsonKey(name: 'relationship_note')
  final String? relationshipNote;

  final String status;

  @JsonKey(name: 'summary_card')
  final String? summaryCard;

  @JsonKey(name: 'summary_updated_at')
  final DateTime? summaryUpdatedAt;

  @JsonKey(name: 'last_synced_at')
  final DateTime? lastSyncedAt;

  const ContactModel({
    required this.id,
    required this.igAccountId,
    this.displayName,
    this.nickname,
    this.relationshipNote,
    required this.status,
    this.summaryCard,
    this.summaryUpdatedAt,
    this.lastSyncedAt,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) =>
      _$ContactModelFromJson(json);

  Map<String, dynamic> toJson() => _$ContactModelToJson(this);

  Contact toDomain() => Contact(
        id: id,
        igAccountId: igAccountId,
        displayName: displayName,
        nickname: nickname,
        relationshipNote: relationshipNote,
        status: status,
        summaryCard: summaryCard,
        summaryUpdatedAt: summaryUpdatedAt,
        lastSyncedAt: lastSyncedAt,
      );
}

@JsonSerializable()
class ContactUpdateRequestModel {
  final String? nickname;

  @JsonKey(name: 'relationship_note')
  final String? relationshipNote;

  const ContactUpdateRequestModel({
    this.nickname,
    this.relationshipNote,
  });

  factory ContactUpdateRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ContactUpdateRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$ContactUpdateRequestModelToJson(this);
}
