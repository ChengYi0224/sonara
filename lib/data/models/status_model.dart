import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/system_status.dart';

part 'status_model.g.dart';

@JsonSerializable()
class StatusModel {
  final String status;
  final DateTime timestamp;

  @JsonKey(name: 'worker_status')
  final Map<String, dynamic>? workerStatus;

  @JsonKey(name: 'active_contact_id')
  final int? activeContactId;

  const StatusModel({
    required this.status,
    required this.timestamp,
    this.workerStatus,
    this.activeContactId,
  });

  factory StatusModel.fromJson(Map<String, dynamic> json) =>
      _$StatusModelFromJson(json);

  Map<String, dynamic> toJson() => _$StatusModelToJson(this);

  SystemStatus toDomain() => SystemStatus(
        status: status,
        timestamp: timestamp,
        workerStatus: workerStatus,
        activeContactId: activeContactId,
      );
}
