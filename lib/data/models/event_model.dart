import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/memory_event.dart';

part 'event_model.g.dart';

@JsonSerializable()
class EventModel {
  final int id;

  @JsonKey(name: 'contact_id')
  final int contactId;

  final String content;

  @JsonKey(name: 'start_time')
  final String? startTime;

  @JsonKey(name: 'end_time')
  final String? endTime;

  @JsonKey(name: 'message_count', defaultValue: 1)
  final int messageCount;

  @JsonKey(defaultValue: 'raw')
  final String status;

  const EventModel({
    required this.id,
    required this.contactId,
    required this.content,
    this.startTime,
    this.endTime,
    this.messageCount = 1,
    this.status = 'raw',
  });

  factory EventModel.fromJson(Map<String, dynamic> json) =>
      _$EventModelFromJson(json);

  Map<String, dynamic> toJson() => _$EventModelToJson(this);

  MemoryEvent toDomain() => MemoryEvent(
        id: id,
        contactId: contactId,
        content: content,
        startTime: startTime == null ? null : DateTime.tryParse(startTime!),
        endTime: endTime == null ? null : DateTime.tryParse(endTime!),
        messageCount: messageCount,
        status: status,
      );
}
