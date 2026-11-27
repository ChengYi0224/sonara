import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/error_message.dart';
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

class MessageThreadState {
  /// 由舊到新排序。
  final List<Message> messages;
  final int? total;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  const MessageThreadState({
    this.messages = const [],
    this.total,
    this.isLoading = true,
    this.isLoadingMore = false,
    this.error,
  });

  bool get hasMore => total == null ? false : messages.length < total!;

  MessageThreadState copyWith({
    List<Message>? messages,
    int? total,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
  }) {
    return MessageThreadState(
      messages: messages ?? this.messages,
      total: total ?? this.total,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
    );
  }
}

/// 後端依 offset 由舊到新分頁；聊天室從最新開始看，所以先算出最後一頁再往前載入。
class MessageThreadNotifier extends StateNotifier<MessageThreadState> {
  MessageThreadNotifier(this._getMessages, this.contactId)
      : super(const MessageThreadState()) {
    refresh();
  }

  static const pageSize = 50;

  final GetMessages _getMessages;
  final int contactId;
  int _windowStart = 0;

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // 第一次請求 limit=1 只為了取得總數
      final probe = await _getMessages(contactId, limit: 1, offset: 0);
      final total = probe.total ?? probe.items.length;
      _windowStart = total > pageSize ? total - pageSize : 0;
      final page = await _getMessages(
        contactId,
        limit: pageSize,
        offset: _windowStart,
      );
      if (!mounted) return;
      state = MessageThreadState(
        messages: page.items,
        total: page.total ?? total,
        isLoading: false,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, error: describeError(e));
    }
  }

  Future<void> loadOlder() async {
    if (state.isLoadingMore || _windowStart == 0) return;
    state = state.copyWith(isLoadingMore: true);
    final nextStart = _windowStart > pageSize ? _windowStart - pageSize : 0;
    try {
      final page = await _getMessages(
        contactId,
        limit: _windowStart - nextStart,
        offset: nextStart,
      );
      if (!mounted) return;
      _windowStart = nextStart;
      state = state.copyWith(
        messages: [...page.items, ...state.messages],
        isLoadingMore: false,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoadingMore: false, error: describeError(e));
    }
  }

  bool get canLoadOlder => _windowStart > 0;
}

final messageThreadProvider = StateNotifierProvider.autoDispose
    .family<MessageThreadNotifier, MessageThreadState, int>((ref, contactId) {
  return MessageThreadNotifier(ref.watch(getMessagesUseCaseProvider), contactId);
});
