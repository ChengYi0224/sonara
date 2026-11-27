import '../../core/network/api_client.dart';
import '../../domain/repositories/i_message_repository.dart';

class MessageRepository implements IMessageRepository {
  final ApiClient apiClient;

  const MessageRepository({required this.apiClient});

  @override
  Future<MessagePage> getMessages(
    int contactId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final response = await apiClient.getMessages(
      contactId,
      limit: limit,
      offset: offset,
    );
    final total = int.tryParse(
      response.response.headers.value('x-total-count') ?? '',
    );
    return MessagePage(
      items: response.data.map((m) => m.toDomain()).toList(),
      total: total,
    );
  }
}
