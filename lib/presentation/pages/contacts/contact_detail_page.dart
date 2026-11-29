import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/entities/contact.dart';
import '../../../domain/entities/contact_actions.dart';
import '../../../domain/entities/memory_event.dart';
import '../../providers/chat_provider.dart';
import '../../providers/contact_provider.dart';
import '../../providers/contact_refresh_provider.dart';
import '../../widgets/avatar.dart';
import '../../widgets/markdown_text.dart';
import '../../widgets/common.dart';
import '../../widgets/state_views.dart';
import 'edit_contact_sheet.dart';

class ContactDetailPage extends ConsumerWidget {
  final int contactId;

  const ContactDetailPage({super.key, required this.contactId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(contactDetailProvider(contactId));

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (detailAsync.hasValue)
            IconButton(
              tooltip: '編輯',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => showEditContactSheet(context, detailAsync.value!),
            ),
        ],
      ),
      body: detailAsync.when(
        data: (contact) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(contactEventsProvider(contactId));
            ref.invalidate(contactDetailProvider(contactId));
            await ref.read(contactDetailProvider(contactId).future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              _Hero(contact: contact),
              const SizedBox(height: 20),
              _ActionRow(contact: contact),
              const SizedBox(height: 16),
              _SummaryCard(contact: contact),
              if (contact.relationshipNote?.isNotEmpty == true) ...[
                const SizedBox(height: 12),
                _NoteCard(note: contact.relationshipNote!),
              ],
              const SizedBox(height: 24),
              _EventTimeline(contactId: contactId),
            ],
          ),
        ),
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(contactDetailProvider(contactId)),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final Contact contact;

  const _Hero({required this.contact});

  @override
  Widget build(BuildContext context) {
    final tracked = contact.status == 'tracked';
    return Column(
      children: [
        Avatar(name: contact.preferredName, size: 84),
        const SizedBox(height: 14),
        Text(
          contact.preferredName,
          textAlign: TextAlign.center,
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '@${contact.igAccountId}',
              style: context.text.bodyMedium?.copyWith(color: context.sonara.muted),
            ),
            const SizedBox(width: 8),
            tracked
                ? Pill(
                    label: '追蹤中',
                    color: context.sonara.gained,
                    background: context.sonara.gainedContainer,
                  )
                : Pill(
                    label: '未追蹤',
                    color: context.sonara.muted,
                    background: context.colors.surfaceContainer,
                  ),
          ],
        ),
        if (contact.lastSyncedAt != null) ...[
          const SizedBox(height: 6),
          Text(
            '最後同步 ${DateFormatter.relative(contact.lastSyncedAt!)}',
            style: context.text.labelSmall?.copyWith(color: context.sonara.subtle),
          ),
        ],
      ],
    );
  }
}

class _ActionRow extends ConsumerWidget {
  final Contact contact;

  const _ActionRow({required this.contact});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: _ActionTile(
            icon: Icons.forum_outlined,
            label: '私訊紀錄',
            onTap: () => context.push('/contacts/${contact.id}/messages'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionTile(
            icon: Icons.auto_awesome_outlined,
            label: '問 AI 閨蜜',
            highlighted: true,
            onTap: () {
              ref.read(chatProvider.notifier).selectContact(contact);
              context.go('/chat');
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionTile(
            icon: Icons.sticky_note_2_outlined,
            label: '備註',
            onTap: () => showEditContactSheet(context, contact),
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = highlighted ? context.colors.primary : context.colors.surfaceContainerLow;
    final fg = highlighted ? context.colors.onPrimary : context.colors.onSurface;
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: highlighted
            ? BorderSide.none
            : BorderSide(color: context.sonara.hairline),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Icon(icon, color: fg, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                style: context.text.labelMedium
                    ?.copyWith(color: fg, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends ConsumerStatefulWidget {
  final Contact contact;

  const _SummaryCard({required this.contact});

  @override
  ConsumerState<_SummaryCard> createState() => _SummaryCardState();
}

class _SummaryCardState extends ConsumerState<_SummaryCard> {
  int get _id => widget.contact.id;

  Future<void> _showResult(ContactRefresh result) {
    final error = result.error;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(error == null ? '更新完成' : '沒有更新成功'),
        content: Text(
          error ??
              [
                result.newMessages > 0 ? '從 IG 抓到 ${result.newMessages} 則新私訊' : 'IG 上沒有新私訊',
                result.summaryUpdated ? '關係摘要已經重寫' : '關係摘要沒有變',
              ].join('\n'),
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('好')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.contact.summaryCard?.trim();
    final hasSummary = summary?.isNotEmpty == true;
    final refresh = ref.watch(contactRefreshProvider(_id));
    ref.listen<ContactRefresh?>(contactRefreshResultProvider(_id), (_, result) {
      if (result == null) return;
      ref.read(contactRefreshResultProvider(_id).notifier).state = null;
      _showResult(result);
    });

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.colors.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            icon: Icons.auto_awesome_rounded,
            title: '關係摘要',
            trailing: TextButton.icon(
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              onPressed: refresh.running
                  ? null
                  : () => ref.read(contactRefreshProvider(_id).notifier).start(),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(hasSummary ? '更新' : '生成'),
            ),
          ),
          if (refresh.running) ...[
            const SizedBox(height: 10),
            const LinearProgressIndicator(minHeight: 3),
            const SizedBox(height: 6),
            Text(
              refresh.step ?? '準備中',
              style: context.text.bodySmall?.copyWith(color: context.sonara.muted),
            ),
          ],
          const SizedBox(height: 10),
          if (hasSummary)
            MarkdownText(summary!, selectable: true, style: context.text.bodyMedium?.copyWith(height: 1.6))
          else
            Text(
              '還沒有摘要',
              style: context.text.bodyMedium?.copyWith(height: 1.6, color: context.sonara.muted),
            ),
          if (widget.contact.summaryUpdatedAt != null) ...[
            const SizedBox(height: 10),
            Text(
              '更新於 ${DateFormatter.relative(widget.contact.summaryUpdatedAt!)}',
              style: context.text.labelSmall?.copyWith(color: context.sonara.subtle),
            ),
          ],
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final String note;

  const _NoteCard({required this.note});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.sticky_note_2_outlined, size: 18, color: context.sonara.warn),
            const SizedBox(width: 10),
            Expanded(child: Text(note, style: context.text.bodyMedium)),
          ],
        ),
      ),
    );
  }
}

class _EventTimeline extends ConsumerWidget {
  final int contactId;

  const _EventTimeline({required this.contactId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(contactEventsProvider(contactId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: SectionHeader(
            icon: Icons.timeline_rounded,
            title: '記憶時間軸',
            trailing: eventsAsync.hasValue
                ? Text(
                    '${eventsAsync.value!.length} 段',
                    style: context.text.labelMedium
                        ?.copyWith(color: context.sonara.muted),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 12),
        eventsAsync.when(
          data: (events) {
            if (events.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  '尚無記憶事件，匯入訊息後按「生成」開始整理。',
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium
                      ?.copyWith(color: context.sonara.muted),
                ),
              );
            }
            return Column(
              children: [
                for (var i = 0; i < events.length; i++)
                  _EventTile(event: events[i], isLast: i == events.length - 1),
              ],
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: LoadingView(),
          ),
          error: (e, _) => TextButton(
            onPressed: () => ref.invalidate(contactEventsProvider(contactId)),
            child: Text('記憶載入失敗，點此重試（${describeError(e)}）'),
          ),
        ),
      ],
    );
  }
}

class _EventTile extends StatelessWidget {
  final MemoryEvent event;
  final bool isLast;

  const _EventTile({required this.event, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final line = context.sonara.hairline;
    final date = event.startTime;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                const SizedBox(height: 6),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: context.colors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(child: Container(width: 2, color: line)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        date == null ? '時間未知' : DateFormatter.formatShortDate(date),
                        style: context.text.labelMedium?.copyWith(
                          color: context.sonara.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '· ${event.messageCount} 則訊息',
                        style: context.text.labelSmall
                            ?.copyWith(color: context.sonara.subtle),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(event.content, style: context.text.bodyMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
