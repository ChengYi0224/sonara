import '../entities/message.dart';

abstract class IMessageRepository {
  Future<List<Message>> getMessages(
    int contactId, {
    int limit = 50,
    int offset = 0,
  });
}
