import '../repositories/i_message_repository.dart';

class GetMessages {
  final IMessageRepository repository;

  const GetMessages(this.repository);

  Future<MessagePage> call(
    int contactId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final page = await repository.getMessages(
      contactId,
      limit: limit,
      offset: offset,
    );

    // 業務邏輯：確保時間遞增呈現對話流
    final sorted = List.of(page.items)
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));

    return MessagePage(items: sorted, total: page.total);
  }
}
