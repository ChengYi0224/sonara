import '../entities/chat_reply.dart';

abstract class IChatRepository {
  Future<ChatReply> send(String message, {int? contactId, bool aboutSelf = false});
}
