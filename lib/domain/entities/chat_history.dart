/// 後端存的一則聊天紀錄。
class ChatHistoryEntry {
  final bool fromUser;
  final String text;
  final DateTime? at;

  const ChatHistoryEntry({required this.fromUser, required this.text, this.at});
}
