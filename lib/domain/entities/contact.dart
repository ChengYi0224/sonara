class Contact {
  final int id;
  final String igAccountId;
  final String? displayName;
  final String? nickname;
  final String? relationshipNote;
  final String status;
  final String? summaryCard;
  final DateTime? summaryUpdatedAt;
  final DateTime? lastSyncedAt;

  const Contact({
    required this.id,
    required this.igAccountId,
    this.displayName,
    this.nickname,
    this.relationshipNote,
    required this.status,
    this.summaryCard,
    this.summaryUpdatedAt,
    this.lastSyncedAt,
  });

  String get preferredName => nickname?.isNotEmpty == true
      ? nickname!
      : (displayName?.isNotEmpty == true ? displayName! : igAccountId);
}
