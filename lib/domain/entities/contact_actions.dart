class TrackResult {
  final String status;
  final String message;
  final int? contactId;
  final int insertedMessages;

  const TrackResult({
    required this.status,
    required this.message,
    this.contactId,
    this.insertedMessages = 0,
  });
}

class ExtractResult {
  final String status;
  final int contactId;
  final int eventsExtracted;
  final bool summaryUpdated;
  final String? summaryCard;

  const ExtractResult({
    required this.status,
    required this.contactId,
    required this.eventsExtracted,
    required this.summaryUpdated,
    this.summaryCard,
  });
}
