import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/date_formatter.dart';
import '../../providers/auth_provider.dart';
import '../../providers/contact_provider.dart';

class ContactListPage extends ConsumerWidget {
  const ContactListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactListProvider);
    final currentFilter = ref.watch(contactFilterStatusProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('聯絡人列表'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: '登出',
            onPressed: () async {
              await ref.read(authStateProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                _buildFilterChip(
                  context,
                  ref,
                  label: '全部',
                  value: null,
                  isSelected: currentFilter == null,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  context,
                  ref,
                  label: '追蹤中 (Tracked)',
                  value: 'tracked',
                  isSelected: currentFilter == 'tracked',
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  context,
                  ref,
                  label: '未追蹤 (Untracked)',
                  value: 'untracked',
                  isSelected: currentFilter == 'untracked',
                ),
              ],
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(contactListProvider);
        },
        child: contactsAsync.when(
          data: (contacts) {
            if (contacts.isEmpty) {
              return const Center(
                child: Text('目前沒有符合條件的聯絡人'),
              );
            }

            return ListView.separated(
              itemCount: contacts.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final contact = contacts[index];
                final hasSummary = contact.summaryCard != null &&
                    contact.summaryCard!.isNotEmpty;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: contact.status == 'tracked'
                        ? Colors.deepPurple.shade100
                        : Colors.grey.shade200,
                    child: Text(
                      contact.preferredName.isNotEmpty
                          ? contact.preferredName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        color: contact.status == 'tracked'
                            ? Colors.deepPurple
                            : Colors.black54,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          contact.preferredName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (contact.status == 'tracked')
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.green.shade300),
                          ),
                          child: Text(
                            'Tracked',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.green.shade800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('IG: @${contact.igAccountId}'),
                      if (hasSummary)
                        Text(
                          contact.summaryCard!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey[700], fontSize: 13),
                        ),
                      if (contact.lastSyncedAt != null)
                        Text(
                          '最後同步：${DateFormatter.formatShortDateTime(contact.lastSyncedAt!)}',
                          style: TextStyle(color: Colors.grey[500], fontSize: 11),
                        ),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    context.push('/contacts/${contact.id}');
                  },
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                const SizedBox(height: 12),
                Text('載入失敗：$error'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => ref.invalidate(contactListProvider),
                  child: const Text('重試'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required String? value,
    required bool isSelected,
  }) {
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: isSelected,
      onSelected: (_) {
        ref.read(contactFilterStatusProvider.notifier).state = value;
      },
    );
  }
}
