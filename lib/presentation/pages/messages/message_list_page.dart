import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/entities/message.dart';
import '../../providers/contact_provider.dart';
import '../../providers/message_provider.dart';
import '../../widgets/state_views.dart';

class MessageListPage extends ConsumerWidget {
  final int contactId;

  const MessageListPage({super.key, required this.contactId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thread = ref.watch(messageThreadProvider(contactId));
    final notifier = ref.read(messageThreadProvider(contactId).notifier);
    final name = ref.watch(contactDetailProvider(contactId)).valueOrNull?.preferredName;

    Widget body;
    if (thread.isLoading) {
      body = const LoadingView();
    } else if (thread.error != null && thread.messages.isEmpty) {
      body = ErrorView(error: thread.error!, onRetry: notifier.refresh);
    } else if (thread.messages.isEmpty) {
      body = const MessageView(
        icon: Icons.forum_outlined,
        title: '還沒有私訊紀錄',
        body: '追蹤對象後，歷史訊息會匯入到這裡。',
      );
    } else {
      body = _Thread(
        messages: thread.messages,
        canLoadOlder: notifier.canLoadOlder,
        isLoadingMore: thread.isLoadingMore,
        onLoadOlder: notifier.loadOlder,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name ?? '私訊紀錄', style: context.text.titleMedium),
            if (thread.total != null)
              Text(
                '共 ${thread.total} 則',
                style: context.text.labelSmall?.copyWith(color: context.sonara.muted),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: '重新整理',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: notifier.refresh,
          ),
        ],
      ),
      body: body,
    );
  }
}

class _Thread extends StatelessWidget {
  final List<Message> messages;
  final bool canLoadOlder;
  final bool isLoadingMore;
  final VoidCallback onLoadOlder;

  const _Thread({
    required this.messages,
    required this.canLoadOlder,
    required this.isLoadingMore,
    required this.onLoadOlder,
  });

  bool _isMe(Message m) {
    final s = m.sender.toLowerCase();
    return s == 'me' || s == 'user' || s == 'self';
  }

  bool _sameDay(DateTime a, DateTime b) {
    final x = a.toLocal(), y = b.toLocal();
    return x.year == y.year && x.month == y.month && x.day == y.day;
  }

  @override
  Widget build(BuildContext context) {
    // reverse: true 讓畫面一開啟就停在最新訊息；index 0 = 最新
    final count = messages.length + (canLoadOlder ? 1 : 0);
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (canLoadOlder &&
            !isLoadingMore &&
            n.metrics.extentAfter < 400) {
          onLoadOlder();
        }
        return false;
      },
      child: ListView.builder(
        reverse: true,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
        itemCount: count,
        itemBuilder: (context, index) {
          if (index == messages.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          final i = messages.length - 1 - index;
          final msg = messages[i];
          final prev = i > 0 ? messages[i - 1] : null;
          final next = i < messages.length - 1 ? messages[i + 1] : null;
          final me = _isMe(msg);
          final showDay = prev == null || !_sameDay(prev.sentAt, msg.sentAt);
          final groupedWithNext = next != null &&
              _isMe(next) == me &&
              _sameDay(next.sentAt, msg.sentAt) &&
              next.sentAt.difference(msg.sentAt).inMinutes < 5;

          return Column(
            children: [
              if (showDay) _DayDivider(date: msg.sentAt),
              _Bubble(message: msg, isMe: me, tail: !groupedWithNext),
            ],
          );
        },
      ),
    );
  }
}

class _DayDivider extends StatelessWidget {
  final DateTime date;

  const _DayDivider({required this.date});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Text(
            DateFormatter.dayHeader(date),
            style: context.text.labelSmall?.copyWith(color: context.sonara.muted),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final Message message;
  final bool isMe;
  final bool tail;

  const _Bubble({required this.message, required this.isMe, required this.tail});

  @override
  Widget build(BuildContext context) {
    final bg = isMe ? context.colors.primary : context.colors.surfaceContainerLow;
    final fg = isMe ? context.colors.onPrimary : context.colors.onSurface;
    const r = Radius.circular(20);
    const small = Radius.circular(6);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: tail ? 10 : 3),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.76,
        ),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        decoration: BoxDecoration(
          color: bg,
          border: isMe ? null : Border.all(color: context.sonara.hairline),
          borderRadius: BorderRadius.only(
            topLeft: r,
            topRight: r,
            bottomLeft: isMe || !tail ? r : small,
            bottomRight: isMe && tail ? small : r,
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            SelectableText(
              message.content,
              style: TextStyle(fontSize: 15, height: 1.4, color: fg),
            ),
            if (tail) ...[
              const SizedBox(height: 3),
              Text(
                DateFormatter.formatTimeOnly(message.sentAt),
                style: TextStyle(fontSize: 10.5, color: fg.withValues(alpha: 0.6)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
