import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/entities/contact.dart';
import '../../providers/contact_provider.dart';
import '../../widgets/avatar.dart';
import '../../widgets/common.dart';
import '../../widgets/state_views.dart';
import 'track_contact_sheet.dart';

class ContactListPage extends ConsumerWidget {
  const ContactListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(filteredContactsProvider);
    final filter = ref.watch(contactFilterStatusProvider);
    final total = ref.watch(contactListProvider).valueOrNull?.length;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTrackContactSheet(context),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('追蹤對象'),
      ),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(contactListProvider.future),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: PageHeading(
                  title: '聯絡人',
                  subtitle: total == null ? '整理中…' : '共 $total 位，AI 會記住你們的故事',
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: TextField(
                    onChanged: (v) =>
                        ref.read(contactSearchQueryProvider.notifier).state = v,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      hintText: '搜尋名字、暱稱或 IG 帳號',
                      prefixIcon: Icon(Icons.search_rounded),
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    children: [
                      for (final (label, value) in const [
                        ('全部', null),
                        ('追蹤中', 'tracked'),
                        ('未追蹤', 'untracked'),
                      ]) ...[
                        ChoiceChip(
                          label: Text(label),
                          selected: filter == value,
                          onSelected: (_) => ref
                              .read(contactFilterStatusProvider.notifier)
                              .state = value,
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ),
              ...contactsAsync.when(
                data: (contacts) => contacts.isEmpty
                    ? [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: MessageView(
                            icon: Icons.person_search_rounded,
                            title: '還沒有符合的聯絡人',
                            body: '按右下角「追蹤對象」輸入 IG 帳號，\n我們會匯入你們的私訊並開始整理記憶。',
                          ),
                        ),
                      ]
                    : [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          sliver: SliverList.separated(
                            itemCount: contacts.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, i) =>
                                _ContactCard(contact: contacts[i]),
                          ),
                        ),
                      ],
                loading: () => [
                  const SliverFillRemaining(child: LoadingView()),
                ],
                error: (e, _) => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorView(
                      error: e,
                      onRetry: () => ref.invalidate(contactListProvider),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final Contact contact;

  const _ContactCard({required this.contact});

  @override
  Widget build(BuildContext context) {
    final tracked = contact.status == 'tracked';
    final summary = contact.summaryCard?.trim();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/contacts/${contact.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Avatar(
                name: contact.preferredName,
                size: 46,
                badge: tracked
                    ? Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: context.sonara.gained,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: context.colors.surfaceContainerLow,
                            width: 2.5,
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            contact.preferredName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '@${contact.igAccountId}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall
                                ?.copyWith(color: context.sonara.subtle),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      summary?.isNotEmpty == true
                          ? summary!
                          : (contact.relationshipNote?.isNotEmpty == true
                              ? contact.relationshipNote!
                              : '尚未生成關係摘要'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium?.copyWith(
                        color: summary?.isNotEmpty == true
                            ? context.colors.onSurface.withValues(alpha: 0.8)
                            : context.sonara.subtle,
                      ),
                    ),
                    if (contact.lastSyncedAt != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.sync_rounded,
                              size: 13, color: context.sonara.subtle),
                          const SizedBox(width: 4),
                          Text(
                            DateFormatter.relative(contact.lastSyncedAt!),
                            style: context.text.labelSmall
                                ?.copyWith(color: context.sonara.subtle),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
