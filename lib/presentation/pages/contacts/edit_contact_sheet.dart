import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/contact.dart';
import '../../providers/contact_provider.dart';
import '../auth/auth_scaffold.dart';

Future<void> showEditContactSheet(BuildContext context, Contact contact) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (_) => _EditContactSheet(contact: contact),
  );
}

class _EditContactSheet extends ConsumerStatefulWidget {
  final Contact contact;

  const _EditContactSheet({required this.contact});

  @override
  ConsumerState<_EditContactSheet> createState() => _EditContactSheetState();
}

class _EditContactSheetState extends ConsumerState<_EditContactSheet> {
  late final _nickname = TextEditingController(text: widget.contact.nickname);
  late final _note = TextEditingController(text: widget.contact.relationshipNote);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _nickname.dispose();
    _note.dispose();
    super.dispose();
  }

  String? _valueOf(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(contactRepositoryProvider).updateContact(
            widget.contact.id,
            nickname: _valueOf(_nickname),
            relationshipNote: _valueOf(_note),
          );
      ref.invalidate(contactDetailProvider(widget.contact.id));
      ref.invalidate(contactListProvider);
      if (mounted) Navigator.of(context).pop();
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
          Text('編輯 ${widget.contact.preferredName}', style: context.text.titleLarge),
          const SizedBox(height: 20),
          TextField(
            controller: _nickname,
            enabled: !_busy,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: '暱稱',
              hintText: widget.contact.displayName ?? widget.contact.igAccountId,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _note,
            enabled: !_busy,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: '關係備註',
              hintText: '例如：大學室友、最近在準備出國…',
              alignLabelWithHint: true,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: TextStyle(color: context.sonara.lost)),
          ],
          const SizedBox(height: 22),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: BusyLabel(busy: _busy, label: '儲存'),
          ),
        ],
      ),
    );
  }
}
