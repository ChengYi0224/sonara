import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/error_message.dart';
import '../../data/repositories/chat_repository.dart';
import '../../domain/entities/contact.dart';
import '../../domain/repositories/i_chat_repository.dart';
import 'core_providers.dart';

final chatRepositoryProvider = Provider<IChatRepository>((ref) {
  return ChatRepository(apiClient: ref.watch(apiClientProvider));
});

enum ChatRole { user, assistant, error }

class ChatBubble {
  final ChatRole role;
  final String text;
  final DateTime at;

  const ChatBubble({required this.role, required this.text, required this.at});
}

class ChatState {
  final List<ChatBubble> bubbles;
  final bool isSending;

  /// 目前討論的對象；null 代表交給後端使用「目前活躍聯絡人」。
  final Contact? contact;

  /// 只聊自己，不帶任何聯絡人的資料。
  final bool aboutSelf;

  const ChatState({
    this.bubbles = const [],
    this.isSending = false,
    this.contact,
    this.aboutSelf = false,
  });

  ChatState copyWith({
    List<ChatBubble>? bubbles,
    bool? isSending,
    Contact? Function()? contact,
  }) {
    return ChatState(
      bubbles: bubbles ?? this.bubbles,
      isSending: isSending ?? this.isSending,
      contact: contact != null ? contact() : this.contact,
      aboutSelf: aboutSelf,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier(this._repository) : super(const ChatState());

  final IChatRepository _repository;

  /// 切換對象時清空對話，避免不同人的上下文混在同一串。
  void selectContact(Contact? contact) {
    if (!state.aboutSelf && contact?.id == state.contact?.id) return;
    state = ChatState(contact: contact);
  }

  /// 只聊自己。
  void selectSelf() {
    if (state.aboutSelf) return;
    state = const ChatState(aboutSelf: true);
  }

  void clear() => state = ChatState(contact: state.contact, aboutSelf: state.aboutSelf);

  Future<void> send(String text) async {
    final message = text.trim();
    if (message.isEmpty || state.isSending) return;

    state = state.copyWith(
      isSending: true,
      bubbles: [
        ...state.bubbles,
        ChatBubble(role: ChatRole.user, text: message, at: DateTime.now()),
      ],
    );

    try {
      final reply = await _repository.send(
        message,
        contactId: state.contact?.id,
        aboutSelf: state.aboutSelf,
      );
      if (!mounted) return;
      state = state.copyWith(
        isSending: false,
        bubbles: [
          ...state.bubbles,
          ChatBubble(role: ChatRole.assistant, text: reply.reply, at: DateTime.now()),
        ],
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isSending: false,
        bubbles: [
          ...state.bubbles,
          ChatBubble(role: ChatRole.error, text: describeError(e), at: DateTime.now()),
        ],
      );
    }
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref.watch(chatRepositoryProvider));
});
