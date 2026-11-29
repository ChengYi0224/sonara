import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/bot_login_status.dart';

part 'bot_login_model.g.dart';

// 對應 bestieAI 的 /bot/login-status、/bot/verification-code、/bot/login-retry 與 /push/*。

@JsonSerializable()
class BotLoginStatusModel {
  @JsonKey(defaultValue: false)
  final bool waiting;
  final String? kind;

  @JsonKey(name: 'last_error')
  final String? lastError;
  final String? blocked;

  const BotLoginStatusModel({required this.waiting, this.kind, this.lastError, this.blocked});

  factory BotLoginStatusModel.fromJson(Map<String, dynamic> json) =>
      _$BotLoginStatusModelFromJson(json);

  Map<String, dynamic> toJson() => _$BotLoginStatusModelToJson(this);

  BotLoginStatus toDomain() => BotLoginStatus(
        waitingForCode: waiting,
        isTwoFactor: kind == 'two_factor',
        lastError: lastError,
        blockedReason: blocked,
      );
}

@JsonSerializable()
class ActionResultModel {
  final bool ok;
  final String message;

  const ActionResultModel({required this.ok, required this.message});

  factory ActionResultModel.fromJson(Map<String, dynamic> json) => _$ActionResultModelFromJson(json);

  Map<String, dynamic> toJson() => _$ActionResultModelToJson(this);
}

@JsonSerializable(createFactory: false)
class VerificationCodeRequest {
  final String code;

  const VerificationCodeRequest({required this.code});

  Map<String, dynamic> toJson() => _$VerificationCodeRequestToJson(this);
}

@JsonSerializable()
class PushKeyModel {
  @JsonKey(name: 'public_key')
  final String publicKey;

  const PushKeyModel({required this.publicKey});

  factory PushKeyModel.fromJson(Map<String, dynamic> json) => _$PushKeyModelFromJson(json);

  Map<String, dynamic> toJson() => _$PushKeyModelToJson(this);
}
