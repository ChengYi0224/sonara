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
class ContactRefreshModel {
  @JsonKey(defaultValue: false)
  final bool running;
  final String? step;

  @JsonKey(name: 'new_messages', defaultValue: 0)
  final int newMessages;

  @JsonKey(name: 'summary_updated', defaultValue: false)
  final bool summaryUpdated;
  final String? error;

  @JsonKey(name: 'finished_at')
  final double? finishedAt;

  const ContactRefreshModel({
    required this.running,
    this.step,
    required this.newMessages,
    required this.summaryUpdated,
    this.error,
    this.finishedAt,
  });

  factory ContactRefreshModel.fromJson(Map<String, dynamic> json) =>
      _$ContactRefreshModelFromJson(json);

  Map<String, dynamic> toJson() => _$ContactRefreshModelToJson(this);

  ContactRefresh toDomain() => ContactRefresh(
        running: running,
        step: step,
        newMessages: newMessages,
        summaryUpdated: summaryUpdated,
        error: error,
        finishedAt: finishedAt == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch((finishedAt! * 1000).round()),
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
