import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/error_message.dart';
import '../../data/repositories/bot_login_repository.dart';
import '../../domain/entities/bot_login_status.dart';
import 'auth_provider.dart';
import 'core_providers.dart';

final botLoginRepositoryProvider = Provider<BotLoginRepository>((ref) {
  return BotLoginRepository(apiClient: ref.watch(apiClientProvider));
});

final pushRepositoryProvider = Provider<PushRepository>((ref) {
  return PushRepository(apiClient: ref.watch(apiClientProvider));
});

/// 每 30 秒看一次 Bot 登入要不要處理。不是擁有者時是 null。
final botLoginStatusProvider = StreamProvider.autoDispose<BotLoginStatus?>((ref) async* {
  final user = await ref.watch(currentUserProvider.future);
  if (!user.isOwner) {
    yield null;
    return;
  }
  final repo = ref.watch(botLoginRepositoryProvider);
  while (true) {
    try {
      yield await repo.getStatus();
    } catch (_) {
      // 連不到後端時不顯示提醒，下一輪再看
    }
    await Future<void>.delayed(const Duration(seconds: 30));
  }
});

enum PushSetting { loading, unsupported, denied, off, on }

/// 這台裝置的推播開關。
class PushNotifier extends StateNotifier<PushSetting> {
  final PushRepository repo;
  String? _publicKey;

  PushNotifier(this.repo) : super(PushSetting.loading) {
    _load();
  }

  Future<void> _load() async {
    if (!repo.supported) {
      state = PushSetting.unsupported;
      return;
    }
    try {
      // 先拿好公鑰，按下開關時才能馬上要通知權限
      _publicKey = await repo.publicKey();
      final on = await repo.syncCurrent();
      state = on ? PushSetting.on : (repo.denied ? PushSetting.denied : PushSetting.off);
    } catch (_) {
      state = repo.denied ? PushSetting.denied : PushSetting.off;
    }
  }

  /// 回傳失敗原因，成功時是 null。
  Future<String?> setEnabled(bool enabled) async {
    try {
      if (enabled) {
        final key = _publicKey;
        if (key == null) return '還在準備，稍後再試';
        final ok = await repo.enable(key);
        state = ok ? PushSetting.on : (repo.denied ? PushSetting.denied : PushSetting.off);
        return ok ? null : '沒有拿到通知權限';
      }
      await repo.disable();
      state = PushSetting.off;
      return null;
    } catch (e) {
      return describeError(e);
    }
  }
}

final pushSettingProvider = StateNotifierProvider.autoDispose<PushNotifier, PushSetting>((ref) {
  return PushNotifier(ref.watch(pushRepositoryProvider));
});
