class Message {
  final int id;
  final int contactId;
  final String igItemId;
  final String sender;
  final String content;
  final DateTime sentAt;
  final DateTime? createdAt;

  const Message({
    required this.id,
    required this.contactId,
    required this.igItemId,
    required this.sender,
    required this.content,
    required this.sentAt,
    this.createdAt,
  });
}
