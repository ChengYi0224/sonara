import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/token.dart';

part 'token_model.g.dart';

@JsonSerializable()
class TokenModel {
  @JsonKey(name: 'access_token')
  final String accessToken;

  @JsonKey(name: 'token_type', defaultValue: 'bearer')
  final String tokenType;

  @JsonKey(name: 'expires_in')
  final int expiresIn;

  const TokenModel({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
  });

  factory TokenModel.fromJson(Map<String, dynamic> json) =>
      _$TokenModelFromJson(json);

  Map<String, dynamic> toJson() => _$TokenModelToJson(this);

  Token toDomain() => Token(
        accessToken: accessToken,
        tokenType: tokenType,
        expiresIn: expiresIn,
      );
}
