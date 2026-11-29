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

/// 從 IG 抓私訊並重寫關係摘要的背景工作。
class ContactRefresh {
  final bool running;

  /// 目前做到哪一步，後端給的白話文字。
  final String? step;
  final int newMessages;
  final bool summaryUpdated;
  final String? error;

  /// 從來沒抓過時是 null。
  final DateTime? finishedAt;

  const ContactRefresh({
    required this.running,
    this.step,
    this.newMessages = 0,
    this.summaryUpdated = false,
    this.error,
    this.finishedAt,
  });

  static const idle = ContactRefresh(running: false);
}
