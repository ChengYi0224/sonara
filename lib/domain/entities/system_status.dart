class SystemStatus {
  final String status;
  final DateTime timestamp;
  final Map<String, dynamic>? workerStatus;
  final int? activeContactId;

  const SystemStatus({
    required this.status,
    required this.timestamp,
    this.workerStatus,
    this.activeContactId,
  });

  bool get isHealthy => status == 'ok';
}
