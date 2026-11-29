import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final int id;
  final String username;
  final String? email;

  @JsonKey(name: 'display_name')
  final String? displayName;

  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  @JsonKey(name: 'is_owner', defaultValue: false)
  final bool isOwner;

  const UserModel({
    required this.id,
    required this.username,
    this.email,
    this.displayName,
    this.avatarUrl,
    this.createdAt,
    this.isOwner = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  User toDomain() => User(
        id: id,
        username: username,
        email: email,
        displayName: displayName,
        avatarUrl: avatarUrl,
        createdAt: createdAt == null ? null : DateTime.tryParse(createdAt!),
        isOwner: isOwner,
      );
}

@JsonSerializable(includeIfNull: false)
class RegisterRequestModel {
  final String username;
  final String password;
  final String? email;

  @JsonKey(name: 'display_name')
  final String? displayName;

  const RegisterRequestModel({
    required this.username,
    required this.password,
    this.email,
    this.displayName,
  });

  factory RegisterRequestModel.fromJson(Map<String, dynamic> json) =>
      _$RegisterRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterRequestModelToJson(this);
}
