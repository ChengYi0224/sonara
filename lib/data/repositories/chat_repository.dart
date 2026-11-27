import '../../core/network/api_client.dart';
import '../../domain/entities/chat_history.dart';
import '../../domain/entities/chat_reply.dart';
import '../../domain/repositories/i_chat_repository.dart';
import '../models/action_models.dart';

class ChatRepository implements IChatRepository {
  final ApiClient apiClient;

  const ChatRepository({required this.apiClient});

  @override
  Future<ChatReply> send(String message, {int? contactId, bool aboutSelf = false}) async {
    final model = await apiClient.chat(
      ChatRequestModel(message: message, contactId: contactId, aboutSelf: aboutSelf),
    );
    return model.toDomain();
  }

  @override
  Future<List<ChatHistoryEntry>> history({int? contactId, bool aboutSelf = false}) async {
    final model = await apiClient.getChatHistory(
      contactId: contactId,
      aboutSelf: aboutSelf ? true : null,
      limit: 50,
    );
    return model.messages.map((m) => m.toDomain()).toList();
  }
}
