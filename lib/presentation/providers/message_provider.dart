import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/message_repository.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/i_message_repository.dart';
import '../../domain/usecases/get_messages.dart';
import 'core_providers.dart';

final messageRepositoryProvider = Provider<IMessageRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MessageRepository(apiClient: apiClient);
});

final getMessagesUseCaseProvider = Provider<GetMessages>((ref) {
  final repository = ref.watch(messageRepositoryProvider);
  return GetMessages(repository);
});

final messageListProvider =
    FutureProvider.autoDispose.family<List<Message>, int>((ref, contactId) async {
  final useCase = ref.watch(getMessagesUseCaseProvider);
  return await useCase(contactId);
});
