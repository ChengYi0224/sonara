import '../entities/message.dart';
import '../repositories/i_message_repository.dart';

class GetMessages {
  final IMessageRepository repository;

  const GetMessages(this.repository);

  Future<List<Message>> call(
    int contactId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final messages = await repository.getMessages(
      contactId,
      limit: limit,
      offset: offset,
    );

    // 業務邏輯：確保時間遞增呈現對話流
    final sorted = List<Message>.from(messages)
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));

    return sorted;
  }
}
