import '../../core/network/api_client.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/i_message_repository.dart';

class MessageRepository implements IMessageRepository {
  final ApiClient apiClient;

  const MessageRepository({required this.apiClient});

  @override
  Future<List<Message>> getMessages(
    int contactId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final models = await apiClient.getMessages(
      contactId,
      limit: limit,
      offset: offset,
    );
    return models.map((m) => m.toDomain()).toList();
  }
}
