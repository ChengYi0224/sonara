class MemoryEvent {
  final int id;
  final int contactId;
  final String content;
  final DateTime? startTime;
  final DateTime? endTime;
  final int messageCount;
  final String status;

  const MemoryEvent({
    required this.id,
    required this.contactId,
    required this.content,
    this.startTime,
    this.endTime,
    this.messageCount = 1,
    this.status = 'raw',
  });
}
