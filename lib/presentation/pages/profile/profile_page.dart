import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/env.dart';
import '../../../core/error/error_message.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/entities/system_status.dart';
import '../../providers/auth_provider.dart';
import '../../providers/bot_login_provider.dart';
import '../../providers/follower_provider.dart';
import '../../widgets/avatar.dart';
import '../../widgets/common.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('登出？'),
        content: const Text('登出後需要重新輸入帳號密碼。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('登出'),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(authStateProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final demo = ref.watch(followerDemoModeProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(systemStatusProvider);
            ref.invalidate(currentUserProvider);
            await ref.read(currentUserProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              const PageHeading(title: '我的'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: user.when(
                      data: (u) => Row(
                        children: [
                          Avatar(name: u.preferredName, imageUrl: u.avatarUrl, size: 56),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(u.preferredName, style: context.text.titleLarge),
                                Text(
                                  [
                                    '@${u.username}',
                                    if (u.email?.isNotEmpty == true) u.email!,
                                  ].join(' · '),
                                  style: context.text.bodySmall
                                      ?.copyWith(color: context.sonara.muted),
                                ),
                                if (u.createdAt != null)
                                  Text(
                                    '加入於 ${DateFormatter.formatShortDate(u.createdAt!)}',
                                    style: context.text.labelSmall
                                        ?.copyWith(color: context.sonara.subtle),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      loading: () => const SizedBox(
                        height: 56,
                        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                      ),
                      error: (e, _) => Text('無法取得個人資料：${describeError(e)}'),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: _BotStatusCard(),
              ),
              const SizedBox(height: 16),
              if (user.valueOrNull?.isOwner == true) const _BotLoginTile(),
              ListTile(
                leading: const Icon(Icons.psychology_outlined),
                title: const Text('AI 記得的你'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.go('/me/memory'),
              ),
              const SizedBox(height: 8),
              _SectionLabel('設定'),
              if (user.valueOrNull?.isOwner == true) const _PushTile(),
              SwitchListTile(
                secondary: const Icon(Icons.science_outlined),
                title: const Text('粉絲動態示範資料'),
                subtitle: const Text('用模擬資料預覽粉絲頁'),
                value: demo,
                onChanged: (v) =>
                    ref.read(followerDemoModeProvider.notifier).state = v,
              ),
              if (user.valueOrNull?.isOwner == true)
                ListTile(
                  leading: Icon(Icons.dns_outlined, color: context.sonara.subtle),
                  title: Text('後端網址', style: TextStyle(color: context.sonara.subtle)),
                  subtitle: Text(Env.apiBaseUrl, style: TextStyle(color: context.sonara.subtle)),
                ),
              const SizedBox(height: 8),
              ListTile(
                leading: Icon(Icons.logout_rounded, color: context.sonara.lost),
                title: Text('登出', style: TextStyle(color: context.sonara.lost)),
                onTap: () => _confirmLogout(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
      child: Text(
        text,
        style: context.text.labelLarge?.copyWith(color: context.sonara.muted),
      ),
    );
  }
}

class _BotStatusCard extends ConsumerWidget {
  const _BotStatusCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(systemStatusProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              icon: Icons.smart_toy_outlined,
              title: 'Bot 背景任務',
              trailing: IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: '重新整理',
                icon: const Icon(Icons.refresh_rounded, size: 20),
                onPressed: () => ref.invalidate(systemStatusProvider),
              ),
            ),
            const SizedBox(height: 8),
            statusAsync.when(
              data: (s) => _StatusBody(status: s),
              loading: () => const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (e, _) => Row(
                children: [
                  Icon(Icons.cloud_off_rounded, size: 18, color: context.sonara.lost),
                  const SizedBox(width: 8),
                  Expanded(child: Text(describeError(e))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBody extends StatelessWidget {
  final SystemStatus status;

  const _StatusBody({required this.status});

  @override
  Widget build(BuildContext context) {
    final w = status.workerStatus ?? const {};
    final running = w['running'] == true;
    final error = w['error']?.toString();
    final target = w['target']?.toString();
    final mode = w['mode']?.toString();
    final detail = w['detail']?.toString();
    final queue = w['queue'];
    final lastUpdate = DateFormatter.tryParse(w['last_update']?.toString());

    final (label, color, bg) = running
        ? ('執行中', context.colors.primary, context.colors.primaryContainer)
        : error != null
            ? ('上次失敗', context.sonara.lost, context.sonara.lostContainer)
            : ('閒置', context.sonara.gained, context.sonara.gainedContainer);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Pill(label: label, color: color, background: bg),
            const SizedBox(width: 8),
            if (target != null)
              Expanded(
                child: Text(
                  [target, if (mode != null) mode].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium,
                ),
              ),
          ],
        ),
        if (running && detail != null) ...[
          const SizedBox(height: 10),
          const LinearProgressIndicator(minHeight: 3),
          const SizedBox(height: 6),
          Text(detail, style: context.text.bodySmall),
        ],
        if (!running && error != null) ...[
          const SizedBox(height: 8),
          Text(
            error,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(color: context.sonara.lost),
          ),
        ],
        if (queue is List && queue.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            '排隊中：${queue.join('、')}',
            style: context.text.bodySmall?.copyWith(color: context.sonara.muted),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          lastUpdate != null
              ? '狀態更新於 ${DateFormatter.relative(lastUpdate)}'
              : (w.isEmpty ? '尚未執行過背景任務' : '伺服器時間 ${DateFormatter.formatShortDateTime(status.timestamp)}'),
          style: context.text.labelSmall?.copyWith(color: context.sonara.subtle),
        ),
      ],
    );
  }
}


class _BotLoginTile extends ConsumerWidget {
  const _BotLoginTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(botLoginStatusProvider).valueOrNull;
    final attention = status?.needsAttention == true;
    return ListTile(
      leading: const Icon(Icons.key_outlined),
      title: const Text('Bot 登入'),
      subtitle: attention
          ? Text(
              status!.waitingForCode ? '需要輸入驗證碼' : '登入停下來了',
              style: TextStyle(color: context.sonara.lost),
            )
          : null,
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => context.go('/me/bot-login'),
    );
  }
}

class _PushTile extends ConsumerWidget {
  const _PushTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setting = ref.watch(pushSettingProvider);
    final subtitle = switch (setting) {
      PushSetting.unsupported => 'iPhone 要先把 Sonara 加到主畫面',
      PushSetting.denied => '通知權限被關掉了，要到瀏覽器設定打開',
      _ => null,
    };
    return SwitchListTile(
      secondary: const Icon(Icons.notifications_outlined),
      title: const Text('Bot 登入通知'),
      subtitle: subtitle == null ? null : Text(subtitle),
      value: setting == PushSetting.on,
      onChanged: setting == PushSetting.on || setting == PushSetting.off
          ? (v) async {
              final error = await ref.read(pushSettingProvider.notifier).setEnabled(v);
              if (error != null && context.mounted) showToast(context, error, error: true);
            }
          : null,
    );
  }
}
