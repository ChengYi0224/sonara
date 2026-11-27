import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/contact_provider.dart';
import '../auth/auth_scaffold.dart';

Future<void> showTrackContactSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (_) => const _TrackContactSheet(),
  );
}

class _TrackContactSheet extends ConsumerStatefulWidget {
  const _TrackContactSheet();

  @override
  ConsumerState<_TrackContactSheet> createState() => _TrackContactSheetState();
}

class _TrackContactSheetState extends ConsumerState<_TrackContactSheet> {
  final _controller = TextEditingController();
  int _limit = 1000;
  bool _busy = false;
  String? _error;

  static const _limits = [200, 1000, 3000, 5000];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final handle = _controller.text.trim().replaceFirst(RegExp(r'^@'), '');
    if (handle.isEmpty) {
      setState(() => _error = '請輸入 IG 帳號');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(contactRepositoryProvider)
          .trackContact(handle, limit: _limit);
      ref.invalidate(contactListProvider);
      if (!mounted) return;
      final router = GoRouter.of(context);
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(
        content: Text(result.insertedMessages > 0
            ? '已追蹤 @$handle，匯入 ${result.insertedMessages} 則訊息'
            : result.message),
      ));
      if (result.contactId != null) {
        router.push('/contacts/${result.contactId}');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = describeError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('追蹤新對象', style: context.text.titleLarge),
          const SizedBox(height: 6),
          Text(
            '匯入你和對方的 IG 私訊，AI 會從中整理事件記憶與關係摘要。',
            style: context.text.bodyMedium?.copyWith(color: context.sonara.muted),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            autofocus: true,
            enabled: !_busy,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'IG 帳號',
              prefixText: '@ ',
              errorText: _error,
            ),
          ),
          const SizedBox(height: 18),
          Text('匯入最近幾則訊息', style: context.text.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final l in _limits)
                ChoiceChip(
                  label: Text('$l'),
                  selected: _limit == l,
                  onSelected: _busy ? null : (_) => setState(() => _limit = l),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: BusyLabel(busy: _busy, label: '開始追蹤'),
          ),
          if (_busy) ...[
            const SizedBox(height: 10),
            Text(
              '匯入中，訊息量大時可能需要一兩分鐘…',
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(color: context.sonara.muted),
            ),
          ],
        ],
      ),
    );
  }
}
