import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/message.dart';

part 'message_model.g.dart';

@JsonSerializable()
class MessageModel {
  final int id;

  @JsonKey(name: 'contact_id')
  final int contactId;

  @JsonKey(name: 'ig_item_id')
  final String igItemId;

  final String sender;
  final String content;

  @JsonKey(name: 'sent_at')
  final DateTime sentAt;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  const MessageModel({
    required this.id,
    required this.contactId,
    required this.igItemId,
    required this.sender,
    required this.content,
    required this.sentAt,
    this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      _$MessageModelFromJson(json);

  Map<String, dynamic> toJson() => _$MessageModelToJson(this);

  Message toDomain() => Message(
        id: id,
        contactId: contactId,
        igItemId: igItemId,
        sender: sender,
        content: content,
        sentAt: sentAt,
        createdAt: createdAt,
      );
}
