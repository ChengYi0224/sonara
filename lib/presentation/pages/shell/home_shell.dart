import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../providers/bot_login_provider.dart';

class HomeShell extends ConsumerWidget {
  final StatefulNavigationShell shell;
  final String location;

  const HomeShell({super.key, required this.shell, this.location = ''});

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.people_outline_rounded),
      selectedIcon: Icon(Icons.people_rounded),
      label: '聯絡人',
    ),
    NavigationDestination(
      icon: Icon(Icons.chat_bubble_outline_rounded),
      selectedIcon: Icon(Icons.chat_bubble_rounded),
      label: '閨蜜 AI',
    ),
    NavigationDestination(
      icon: Icon(Icons.radar_outlined),
      selectedIcon: Icon(Icons.radar_rounded),
      label: '粉絲動態',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline_rounded),
      selectedIcon: Icon(Icons.person_rounded),
      label: '我的',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(botLoginStatusProvider).valueOrNull;
    // 已經在 Bot 登入頁時不用再提醒
    final alert = status != null && status.needsAttention && location != '/me/bot-login';
    return Scaffold(
      body: Column(
        children: [
          if (alert) _BotLoginAlert(waitingForCode: status.waitingForCode),
          Expanded(
            // 提醒條已經避開瀏海，底下的頁面不用再留一次
            child: alert ? MediaQuery.removePadding(context: context, removeTop: true, child: shell) : shell,
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Theme.of(context).dividerTheme.color!),
          ),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          destinations: _destinations,
          onDestinationSelected: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
        ),
      ),
    );
  }
}


/// Bot 登入要驗證碼或卡住時，頂端顯示一條提醒，點了到 Bot 登入頁。
class _BotLoginAlert extends StatelessWidget {
  final bool waitingForCode;

  const _BotLoginAlert({required this.waitingForCode});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.sonara.lostContainer,
      child: SafeArea(
        bottom: false,
        child: ListTile(
          dense: true,
          leading: Icon(Icons.key_outlined, color: context.sonara.lost),
          title: Text(waitingForCode ? 'Bot 登入需要驗證碼' : 'Bot 登入停下來了'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.go('/me/bot-login'),
        ),
      ),
    );
  }
}
