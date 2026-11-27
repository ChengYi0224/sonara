/// 一段聊天紀錄。contactId 是後端實際用的聊天對象，只聊自己時為 null。
typedef ChatHistory = ({int? contactId, List<ChatHistoryEntry> entries});

/// 後端存的一則聊天紀錄。
class ChatHistoryEntry {
  final bool fromUser;
  final String text;
  final DateTime? at;

  const ChatHistoryEntry({required this.fromUser, required this.text, this.at});
}
