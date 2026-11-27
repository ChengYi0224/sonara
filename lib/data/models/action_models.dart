import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/chat_history.dart';
import '../../domain/entities/chat_reply.dart';
import '../../domain/entities/contact_actions.dart';

part 'action_models.g.dart';

@JsonSerializable(includeIfNull: false)
class ChatRequestModel {
  final String message;

  @JsonKey(name: 'contact_id')
  final int? contactId;

  /// 只聊使用者自己，不帶任何聯絡人的資料。
  @JsonKey(name: 'about_self', defaultValue: false)
  final bool aboutSelf;

  const ChatRequestModel({required this.message, this.contactId, this.aboutSelf = false});

  factory ChatRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ChatRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChatRequestModelToJson(this);
}

@JsonSerializable()
class ChatResponseModel {
  final String reply;

  @JsonKey(name: 'contact_id')
  final int? contactId;

  const ChatResponseModel({required this.reply, this.contactId});

  factory ChatResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ChatResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChatResponseModelToJson(this);

  ChatReply toDomain() => ChatReply(reply: reply, contactId: contactId);
}

@JsonSerializable()
class TrackRequestModel {
  @JsonKey(name: 'ig_account_id')
  final String igAccountId;

  final int limit;

  const TrackRequestModel({required this.igAccountId, this.limit = 1000});

  factory TrackRequestModel.fromJson(Map<String, dynamic> json) =>
      _$TrackRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$TrackRequestModelToJson(this);
}

@JsonSerializable()
class TrackResponseModel {
  final String status;
  final String message;

  @JsonKey(name: 'contact_id')
  final int? contactId;

  @JsonKey(name: 'inserted_messages', defaultValue: 0)
  final int insertedMessages;

  const TrackResponseModel({
    required this.status,
    required this.message,
    this.contactId,
    this.insertedMessages = 0,
  });

  factory TrackResponseModel.fromJson(Map<String, dynamic> json) =>
      _$TrackResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$TrackResponseModelToJson(this);

  TrackResult toDomain() => TrackResult(
        status: status,
        message: message,
        contactId: contactId,
        insertedMessages: insertedMessages,
      );
}

@JsonSerializable()
class ExtractResponseModel {
  final String status;

  @JsonKey(name: 'contact_id')
  final int contactId;

  @JsonKey(name: 'events_extracted')
  final int eventsExtracted;

  @JsonKey(name: 'summary_updated')
  final bool summaryUpdated;

  @JsonKey(name: 'summary_card')
  final String? summaryCard;

  const ExtractResponseModel({
    required this.status,
    required this.contactId,
    required this.eventsExtracted,
    required this.summaryUpdated,
    this.summaryCard,
  });

  factory ExtractResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ExtractResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$ExtractResponseModelToJson(this);

  ExtractResult toDomain() => ExtractResult(
        status: status,
        contactId: contactId,
        eventsExtracted: eventsExtracted,
        summaryUpdated: summaryUpdated,
        summaryCard: summaryCard,
      );
}

@JsonSerializable()
class ChatHistoryItemModel {
  final String role;
  final String content;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  const ChatHistoryItemModel({required this.role, required this.content, this.createdAt});

  factory ChatHistoryItemModel.fromJson(Map<String, dynamic> json) =>
      _$ChatHistoryItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChatHistoryItemModelToJson(this);

  ChatHistoryEntry toDomain() =>
      ChatHistoryEntry(fromUser: role == 'user', text: content, at: createdAt);
}

@JsonSerializable()
class ChatHistoryModel {
  @JsonKey(name: 'contact_id')
  final int? contactId;

  @JsonKey(defaultValue: <ChatHistoryItemModel>[])
  final List<ChatHistoryItemModel> messages;

  const ChatHistoryModel({this.contactId, required this.messages});

  factory ChatHistoryModel.fromJson(Map<String, dynamic> json) => _$ChatHistoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChatHistoryModelToJson(this);
}
