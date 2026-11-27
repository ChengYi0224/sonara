import '../entities/chat_history.dart';
import '../entities/chat_reply.dart';

abstract class IChatRepository {
  Future<ChatReply> send(String message, {int? contactId, bool aboutSelf = false});

  /// 後端存的聊天紀錄，由舊到新。
  Future<List<ChatHistoryEntry>> history({int? contactId, bool aboutSelf = false});
}
