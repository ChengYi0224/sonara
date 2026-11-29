import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// 頁面頂端的提示條：要處理才會消失的錯誤或警告，點了帶到處理的地方。
/// 會自己避開瀏海，放在它下面的內容要用 MediaQuery.removePadding 拿掉上方留白。
class AlertBar extends StatelessWidget {
  final IconData icon;
  final String message;
  final VoidCallback? onTap;

  const AlertBar({super.key, required this.icon, required this.message, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.sonara.lostContainer,
      child: SafeArea(
        bottom: false,
        child: ListTile(
          dense: true,
          leading: Icon(icon, color: context.sonara.lost),
          title: Text(message),
          trailing: onTap == null ? null : const Icon(Icons.chevron_right_rounded),
          onTap: onTap,
        ),
      ),
    );
  }
}
