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

  /// 正在從後端載入之前的聊天紀錄。
  final bool isLoadingHistory;

  /// 目前討論的對象；null 代表交給後端使用「目前活躍聯絡人」。
  final Contact? contact;

  /// 只聊自己，不帶任何聯絡人的資料。
  final bool aboutSelf;

  /// 選「自動」但沒有追蹤中的聯絡人，後端實際上是只聊自己。
  final bool autoIsSelf;

  const ChatState({
    this.bubbles = const [],
    this.isSending = false,
    this.isLoadingHistory = false,
    this.contact,
    this.aboutSelf = false,
    this.autoIsSelf = false,
  });

  ChatState copyWith({
    List<ChatBubble>? bubbles,
    bool? isSending,
    bool? isLoadingHistory,
    bool? autoIsSelf,
    Contact? Function()? contact,
  }) {
    return ChatState(
      bubbles: bubbles ?? this.bubbles,
      isSending: isSending ?? this.isSending,
      isLoadingHistory: isLoadingHistory ?? this.isLoadingHistory,
      contact: contact != null ? contact() : this.contact,
      aboutSelf: aboutSelf,
      autoIsSelf: autoIsSelf ?? this.autoIsSelf,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier(this._repository, {bool loadInitialHistory = true}) : super(const ChatState()) {
    if (loadInitialHistory) loadHistory();
  }

  final IChatRepository _repository;

  /// 每次載入加一，切換對象後，舊對象的載入結果回來時就丟掉。
  int _historyRequest = 0;

  /// 切換對象時換成那個對象的聊天紀錄，避免不同人的上下文混在同一串。
  void selectContact(Contact? contact) {
    if (!state.aboutSelf && contact?.id == state.contact?.id) return;
    state = ChatState(contact: contact);
    loadHistory();
  }

  /// 只聊自己。
  void selectSelf() {
    if (state.aboutSelf) return;
    state = const ChatState(aboutSelf: true);
    loadHistory();
  }

  bool get _isAuto => !state.aboutSelf && state.contact == null;

  /// 從後端載入目前對象之前的聊天紀錄。失敗時保持空白，不影響繼續聊天。
  Future<void> loadHistory() async {
    final request = ++_historyRequest;
    state = state.copyWith(isLoadingHistory: true);
    try {
      final history = await _repository.history(
        contactId: state.contact?.id,
        aboutSelf: state.aboutSelf,
      );
      if (!mounted || request != _historyRequest) return;
      state = state.copyWith(
        isLoadingHistory: false,
        autoIsSelf: _isAuto && history.contactId == null,
        bubbles: [
          for (final e in history.entries)
            ChatBubble(
              role: e.fromUser ? ChatRole.user : ChatRole.assistant,
              text: e.text,
              at: e.at ?? DateTime.now(),
            ),
          // 載入期間已經送出的訊息接在後面
          ...state.bubbles,
        ],
      );
    } catch (_) {
      if (!mounted || request != _historyRequest) return;
      state = state.copyWith(isLoadingHistory: false);
    }
  }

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
        autoIsSelf: _isAuto && reply.contactId == null,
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
