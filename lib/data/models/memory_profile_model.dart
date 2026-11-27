import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/memory_profile.dart';

part 'memory_profile_model.g.dart';

// 對應 bestieAI 的 GET / PUT /profile。

@JsonSerializable()
class MemoryProfileModel {
  @JsonKey(defaultValue: '')
  final String content;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  @JsonKey(name: 'edited_by_user', defaultValue: false)
  final bool editedByUser;

  const MemoryProfileModel({required this.content, this.updatedAt, required this.editedByUser});

  factory MemoryProfileModel.fromJson(Map<String, dynamic> json) =>
      _$MemoryProfileModelFromJson(json);

  Map<String, dynamic> toJson() => _$MemoryProfileModelToJson(this);

  MemoryProfile toDomain() =>
      MemoryProfile(content: content, updatedAt: updatedAt, editedByUser: editedByUser);
}

@JsonSerializable(createFactory: false)
class MemoryProfileUpdateRequest {
  final String content;

  const MemoryProfileUpdateRequest({required this.content});

  Map<String, dynamic> toJson() => _$MemoryProfileUpdateRequestToJson(this);
}
