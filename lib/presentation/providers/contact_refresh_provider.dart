import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/error_message.dart';
import '../../domain/entities/contact_actions.dart';
import '../../domain/repositories/i_contact_repository.dart';
import 'contact_provider.dart';

/// 一位聯絡人的「從 IG 抓私訊並重寫摘要」進度。還在跑時每 2 秒問一次後端。
class ContactRefreshNotifier extends StateNotifier<ContactRefresh> {
  final IContactRepository repo;
  final int contactId;

  /// 這次跑完時呼叫一次，畫面用來跳出結果、重新載入聯絡人。
  final void Function(ContactRefresh result) onFinished;
  Timer? _timer;

  ContactRefreshNotifier(this.repo, this.contactId, {required this.onFinished})
      : super(ContactRefresh.idle) {
    _poll(initial: true);
  }

  Future<void> start() async {
    if (state.running) return;
    state = const ContactRefresh(running: true);
    try {
      state = await repo.startRefresh(contactId);
      _schedule();
    } catch (e) {
      state = ContactRefresh(running: false, error: describeError(e), finishedAt: DateTime.now());
      onFinished(state);
    }
  }

  Future<void> _poll({bool initial = false}) async {
    try {
      final next = await repo.refreshStatus(contactId);
      if (!mounted) return;
      final wasRunning = state.running;
      state = next;
      if (next.running) {
        _schedule();
      } else if (wasRunning && !initial) {
        onFinished(next);
      }
    } catch (_) {
      // 連不到後端時稍後再問
      if (mounted && state.running) _schedule();
    }
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 2), _poll);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// 跑完的結果，畫面 listen 這個來跳出視窗。
final contactRefreshResultProvider = StateProvider.family<ContactRefresh?, int>((ref, id) => null);

final contactRefreshProvider =
    StateNotifierProvider.autoDispose.family<ContactRefreshNotifier, ContactRefresh, int>((ref, id) {
  return ContactRefreshNotifier(
    ref.watch(contactRepositoryProvider),
    id,
    onFinished: (result) {
      ref.invalidate(contactDetailProvider(id));
      ref.invalidate(contactEventsProvider(id));
      ref.invalidate(contactListProvider);
      ref.read(contactRefreshResultProvider(id).notifier).state = result;
    },
  );
});
