import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/contact.dart';
import '../../providers/chat_provider.dart';
import '../../providers/contact_provider.dart';
import '../../widgets/markdown_text.dart';
import '../../widgets/avatar.dart';
import '../../widgets/brand_mark.dart';

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send([String? preset]) {
    final text = preset ?? _input.text;
    if (text.trim().isEmpty) return;
    ref.read(chatProvider.notifier).send(text);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(chatProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text('閨蜜 AI'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _ContactSelector(
                contact: chat.contact,
                aboutSelf: chat.aboutSelf || chat.autoIsSelf,
                auto: chat.contact == null && !chat.aboutSelf,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: chat.bubbles.isEmpty && chat.isLoadingHistory
                ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                : chat.bubbles.isEmpty
                ? _EmptyChat(contact: chat.contact, aboutSelf: chat.aboutSelf || chat.autoIsSelf, onPick: _send)
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    itemCount: chat.bubbles.length + (chat.isSending ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (chat.isSending && index == 0) {
                        return const _TypingBubble();
                      }
                      final offset = chat.isSending ? 1 : 0;
                      final bubble =
                          chat.bubbles[chat.bubbles.length - 1 - (index - offset)];
                      return _ChatBubbleView(bubble: bubble);
                    },
                  ),
          ),
          _Composer(
            controller: _input,
            enabled: !chat.isSending,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}

class _ContactSelector extends ConsumerWidget {
  final Contact? contact;
  final bool aboutSelf;
  final bool auto;

  const _ContactSelector({required this.contact, required this.aboutSelf, required this.auto});

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final picked = await showModalBottomSheet<_Pick>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => const _ContactPickerSheet(),
    );
    if (picked == null) return;
    final notifier = ref.read(chatProvider.notifier);
    if (picked.aboutSelf) {
      notifier.selectSelf();
    } else {
      notifier.selectContact(picked.contact);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ActionChip(
      avatar: aboutSelf
          ? Icon(Icons.person_outline_rounded, size: 18, color: context.colors.primary)
          : contact == null
              ? Icon(Icons.bolt_rounded, size: 18, color: context.colors.primary)
              : Avatar(name: contact!.preferredName, size: 22),
      label: Text(
        aboutSelf
            ? (auto ? '自動：目前沒有追蹤的人，只聊你自己' : '只聊我自己')
            : contact == null
                ? '聊天對象：自動（目前活躍的人）'
                : '正在聊：${contact!.preferredName}',
      ),
      onPressed: () => _pick(context, ref),
    );
  }
}

class _Pick {
  final Contact? contact;
  final bool aboutSelf;
  const _Pick(this.contact, {this.aboutSelf = false});
}

class _ContactPickerSheet extends ConsumerWidget {
  const _ContactPickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contacts = ref.watch(contactListProvider);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text('想聊誰？', style: context.text.titleLarge),
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: context.colors.primaryContainer,
              child: Icon(Icons.bolt_rounded, color: context.colors.primary),
            ),
            title: const Text('自動'),
            subtitle: const Text('使用 Bot 目前活躍的聯絡人'),
            onTap: () => Navigator.pop(context, const _Pick(null)),
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: context.colors.primaryContainer,
              child: Icon(Icons.person_outline_rounded, color: context.colors.primary),
            ),
            title: const Text('只聊我自己'),
            subtitle: const Text('不帶任何聯絡人的資料'),
            onTap: () => Navigator.pop(context, const _Pick(null, aboutSelf: true)),
          ),
          const Divider(indent: 20, endIndent: 20),
          Flexible(
            child: contacts.when(
              data: (list) => ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  for (final c in list)
                    ListTile(
                      leading: Avatar(name: c.preferredName, size: 40),
                      title: Text(c.preferredName),
                      subtitle: Text('@${c.igAccountId}'),
                      onTap: () => Navigator.pop(context, _Pick(c)),
                    ),
                ],
              ),
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => const Padding(
                padding: EdgeInsets.all(24),
                child: Text('聯絡人載入失敗'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  final Contact? contact;
  final bool aboutSelf;
  final ValueChanged<String> onPick;

  const _EmptyChat({required this.contact, required this.aboutSelf, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final who = contact?.preferredName ?? '他';
    final prompts = aboutSelf
        ? ['今天晚餐吃什麼好？', '我最近有點累', '幫我想想這週末要做什麼']
        : [
            '$who最近過得怎麼樣？',
            '我們上次聊到什麼？',
            '幫我想想怎麼回$who的訊息',
            '$who有什麼重要的日子要記得？',
          ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      children: [
        const Center(child: BrandMark(size: 52)),
        const SizedBox(height: 18),
        Text(
          '有什麼想聊的？',
          textAlign: TextAlign.center,
          style: context.text.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          aboutSelf ? 'AI 會參考它記得的你來回答' : 'AI 會參考你們的對話記憶來回答',
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(color: context.sonara.muted),
        ),
        const SizedBox(height: 28),
        for (final p in prompts)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                foregroundColor: context.colors.onSurface,
                textStyle: context.text.bodyMedium,
              ),
              onPressed: () => onPick(p),
              child: Text(p),
            ),
          ),
      ],
    );
  }
}

class _ChatBubbleView extends StatelessWidget {
  final ChatBubble bubble;

  const _ChatBubbleView({required this.bubble});

  @override
  Widget build(BuildContext context) {
    final isUser = bubble.role == ChatRole.user;
    final isError = bubble.role == ChatRole.error;

    final Color bg;
    final Color fg;
    if (isUser) {
      bg = context.colors.primary;
      fg = context.colors.onPrimary;
    } else if (isError) {
      bg = context.sonara.lostContainer;
      fg = context.sonara.lost;
    } else {
      bg = context.colors.surfaceContainerLow;
      fg = context.colors.onSurface;
    }

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
        decoration: BoxDecoration(
          color: bg,
          border: isUser || isError ? null : Border.all(color: context.sonara.hairline),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 6),
            bottomRight: Radius.circular(isUser ? 6 : 20),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isError) ...[
              Icon(Icons.error_outline_rounded, size: 18, color: fg),
              const SizedBox(width: 6),
            ],
            Flexible(
              // AI 的回覆是 Markdown；使用者自己打的字和錯誤訊息照原樣顯示
              child: isUser || isError
                  ? SelectableText(
                      bubble.text,
                      style: TextStyle(fontSize: 15, height: 1.5, color: fg),
                    )
                  : MarkdownText(
                      bubble.text,
                      selectable: true,
                      style: TextStyle(fontSize: 15, height: 1.5, color: fg),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLow,
          border: Border.all(color: context.sonara.hairline),
          borderRadius: BorderRadius.circular(20),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++) ...[
                Opacity(
                  opacity: 0.3 +
                      0.7 *
                          (1 - ((_controller.value * 3 - i).abs().clamp(0.0, 1.0))),
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: context.sonara.muted,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                if (i < 2) const SizedBox(width: 4),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;

  const _Composer({
    required this.controller,
    required this.enabled,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.sonara.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: '輸入訊息…',
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: context.colors.outline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: context.colors.outline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide:
                        BorderSide(color: context.colors.primary, width: 1.6),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: '送出',
              onPressed: enabled ? onSend : null,
              icon: const Icon(Icons.arrow_upward_rounded),
              style: IconButton.styleFrom(minimumSize: const Size(46, 46)),
            ),
          ],
        ),
      ),
    );
  }
}
