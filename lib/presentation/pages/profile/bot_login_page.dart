import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/bot_login_status.dart';
import '../../providers/bot_login_provider.dart';
import '../../widgets/common.dart';
import '../../widgets/state_views.dart';

/// Bot 登入：IG 要驗證碼時在這裡輸入，登入卡住時處理完按重新登入。
class BotLoginPage extends ConsumerStatefulWidget {
  const BotLoginPage({super.key});

  @override
  ConsumerState<BotLoginPage> createState() => _BotLoginPageState();
}

class _BotLoginPageState extends ConsumerState<BotLoginPage> {
  final _code = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  /// [showFailure] 為 false 時，失敗原因交給輸入框下方顯示，不另外跳提示。
  Future<void> _run(Future<(bool, String)> Function() action, {bool showFailure = true}) async {
    setState(() => _busy = true);
    try {
      final (ok, message) = await action();
      if (!mounted) return;
      if (ok || showFailure) showToast(context, message, error: !ok);
      _code.clear();
      ref.invalidate(botLoginStatusProvider);
    } catch (e) {
      if (mounted) showToast(context, describeError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submit() {
    if (_code.text.trim().isEmpty || _busy) return;
    final repo = ref.read(botLoginRepositoryProvider);
    _run(() => repo.submitCode(_code.text), showFailure: false);
  }

  @override
  Widget build(BuildContext context) {
    final statusAsync = ref.watch(botLoginStatusProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bot 登入')),
      body: statusAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(botLoginStatusProvider)),
        data: (status) {
          if (status == null) {
            return const MessageView(icon: Icons.lock_outline_rounded, title: '只有擁有者能管理 Bot 登入');
          }
          if (status.blockedReason != null) return _blocked(status);
          if (status.waitingForCode) return _codeForm(status);
          return MessageView(
            icon: Icons.check_circle_outline_rounded,
            tint: context.sonara.gained,
            title: 'Bot 登入正常',
          );
        },
      ),
    );
  }

  Widget _blocked(BotLoginStatus status) {
    final repo = ref.read(botLoginRepositoryProvider);
    return MessageView(
      icon: Icons.error_outline_rounded,
      tint: context.sonara.lost,
      title: 'Bot 登入停下來了',
      body: status.blockedReason,
      action: FilledButton(
        onPressed: _busy ? null : () => _run(repo.retry),
        child: const Text('重新登入'),
      ),
    );
  }

  Widget _codeForm(BotLoginStatus status) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        Text('IG 要驗證碼', style: context.text.titleLarge),
        const SizedBox(height: 6),
        Text(
          status.isTwoFactor ? '輸入驗證器 App 或簡訊裡的驗證碼' : '輸入 IG 寄到信箱或簡訊的驗證碼',
          style: context.text.bodyMedium?.copyWith(color: context.sonara.muted),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _code,
          autofocus: true,
          enabled: !_busy,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          style: context.text.headlineSmall?.copyWith(letterSpacing: 6),
          decoration: InputDecoration(
            hintText: '6 位數字',
            errorText: status.lastError,
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('送出'),
        ),
      ],
    );
  }
}
