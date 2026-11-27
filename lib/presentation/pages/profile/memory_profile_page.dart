import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/entities/memory_profile.dart';
import '../../providers/memory_profile_provider.dart';
import '../../widgets/common.dart';
import '../../widgets/state_views.dart';

/// 「AI 記得的你」：查看與改寫每次聊天都會帶給 AI 的個人檔案。
class MemoryProfilePage extends ConsumerStatefulWidget {
  const MemoryProfilePage({super.key});

  @override
  ConsumerState<MemoryProfilePage> createState() => _MemoryProfilePageState();
}

class _MemoryProfilePageState extends ConsumerState<MemoryProfilePage> {
  TextEditingController? _editor;
  bool _saving = false;

  void _startEditing(MemoryProfile profile) {
    setState(() => _editor = TextEditingController(
          text: profile.isEmpty ? _template : profile.content,
        ));
  }

  void _cancel() {
    _editor?.dispose();
    setState(() => _editor = null);
  }

  Future<void> _save() async {
    final editor = _editor;
    if (editor == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(memoryProfileRepositoryProvider).saveProfile(editor.text);
      ref.invalidate(memoryProfileProvider);
      if (!mounted) return;
      editor.dispose();
      setState(() => _editor = null);
      showToast(context, '已儲存');
    } catch (e) {
      if (mounted) showToast(context, describeError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _editor?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(memoryProfileProvider);
    final editing = _editor != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI 記得的你'),
        actions: [
          if (editing) ...[
            TextButton(onPressed: _saving ? null : _cancel, child: const Text('取消')),
            TextButton(onPressed: _saving ? null : _save, child: const Text('儲存')),
          ] else if (profileAsync.hasValue)
            TextButton(
              onPressed: () => _startEditing(profileAsync.requireValue),
              child: const Text('編輯'),
            ),
        ],
      ),
      body: editing
          ? Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: TextField(
                controller: _editor,
                enabled: !_saving,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: context.text.bodyMedium?.copyWith(height: 1.6),
                decoration: const InputDecoration(
                  helperText: '每段用「## 標題」開頭，每條用「- 」開頭',
                ),
              ),
            )
          : profileAsync.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(
                error: e,
                onRetry: () => ref.invalidate(memoryProfileProvider),
              ),
              data: (profile) => RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(memoryProfileProvider);
                  await ref.read(memoryProfileProvider.future);
                },
                child: _ProfileView(profile: profile),
              ),
            ),
    );
  }
}

const _template = '''## 習慣與偏好
-

## 希望怎麼被對待
-

## 在意的人
-

## 最近的狀況
- ''';

class _ProfileView extends StatelessWidget {
  final MemoryProfile profile;

  const _ProfileView({required this.profile});

  @override
  Widget build(BuildContext context) {
    if (profile.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 48),
          Icon(Icons.psychology_outlined, size: 48, color: context.sonara.subtle),
          const SizedBox(height: 16),
          Text(
            '還沒有內容。跟 AI 聊天時提到自己的事，這裡會自動整理出來。',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(color: context.sonara.muted),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        for (final section in profile.sections) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section.title, style: context.text.titleSmall),
                  const SizedBox(height: 8),
                  if (section.items.isEmpty)
                    Text(
                      '還不知道',
                      style: context.text.bodyMedium?.copyWith(color: context.sonara.subtle),
                    )
                  else
                    for (final item in section.items)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text('・$item', style: context.text.bodyMedium),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (profile.updatedAt != null)
          Text(
            '更新於 ${DateFormatter.relative(profile.updatedAt!)}',
            textAlign: TextAlign.center,
            style: context.text.labelSmall?.copyWith(color: context.sonara.subtle),
          ),
      ],
    );
  }
}
