import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/entities/follower.dart';
import '../../widgets/avatar.dart';
import '../../widgets/common.dart';

String? _followedForLabel(FollowerChange c) {
  final d = c.followedFor;
  if (d == null || d.inDays < 1) return null;
  if (d.inDays >= 365) {
    final years = d.inDays / 365;
    return '追蹤你約 ${years.toStringAsFixed(years >= 3 ? 0 : 1)} 年';
  }
  if (d.inDays >= 60) return '追蹤你約 ${(d.inDays / 30).round()} 個月';
  return '追蹤你 ${d.inDays} 天';
}

class FollowerChangeTile extends StatelessWidget {
  final FollowerChange change;

  const FollowerChangeTile({super.key, required this.change});

  @override
  Widget build(BuildContext context) {
    final lost = change.type == FollowerChangeType.lost;
    final stillFollowing = lost && change.isFollowingBack == true;
    final followedFor = lost ? _followedForLabel(change) : null;

    return InkWell(
      onTap: () => showFollowerDetailSheet(context, change),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Avatar(
              name: change.username,
              imageUrl: change.profilePicUrl,
              size: 46,
              badge: _ChangeBadge(lost: lost),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    change.username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (change.fullName?.isNotEmpty == true) change.fullName!,
                      if (followedFor != null) followedFor,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall
                        ?.copyWith(color: context.sonara.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  DateFormatter.formatTimeOnly(change.detectedAt),
                  style: context.text.labelSmall
                      ?.copyWith(color: context.sonara.subtle),
                ),
                if (stillFollowing) ...[
                  const SizedBox(height: 4),
                  Pill(
                    label: '你仍追蹤',
                    color: context.sonara.warn,
                    background: context.sonara.warnContainer,
                  ),
                ] else if (!lost && change.isFollowingBack == false) ...[
                  const SizedBox(height: 4),
                  Pill(
                    label: '尚未回追',
                    color: context.colors.primary,
                    background: context.colors.primaryContainer,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChangeBadge extends StatelessWidget {
  final bool lost;

  const _ChangeBadge({required this.lost});

  @override
  Widget build(BuildContext context) {
    final color = lost ? context.sonara.lost : context.sonara.gained;
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: context.colors.surface, width: 2),
      ),
      child: Icon(
        lost ? Icons.remove_rounded : Icons.add_rounded,
        size: 12,
        color: Colors.white,
      ),
    );
  }
}

Future<void> showFollowerDetailSheet(BuildContext context, FollowerChange change) {
  return showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    builder: (_) => _FollowerDetailSheet(change: change),
  );
}

class _FollowerDetailSheet extends StatelessWidget {
  final FollowerChange change;

  const _FollowerDetailSheet({required this.change});

  Future<void> _openProfile(BuildContext context) async {
    final uri = Uri.parse('https://www.instagram.com/${change.username}/');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      showToast(context, '無法開啟 Instagram', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lost = change.type == FollowerChangeType.lost;
    final followedFor = _followedForLabel(change);
    final facts = <(IconData, String)>[
      (
        lost ? Icons.person_remove_outlined : Icons.person_add_alt_outlined,
        '${lost ? '退追' : '開始追蹤'}於 ${DateFormatter.formatShortDateTime(change.detectedAt)}',
      ),
      if (lost && followedFor != null) (Icons.hourglass_bottom_rounded, followedFor),
      if (change.isFollowingBack != null)
        (
          change.isFollowingBack! ? Icons.swap_horiz_rounded : Icons.east_rounded,
          change.isFollowingBack! ? '你目前仍在追蹤對方' : '你沒有追蹤對方',
        ),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Avatar(
                name: change.username,
                imageUrl: change.profilePicUrl,
                size: 72,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              change.displayName,
              textAlign: TextAlign.center,
              style: context.text.titleLarge,
            ),
            Text(
              '@${change.username}',
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(color: context.sonara.muted),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Column(
                children: [
                  for (final (icon, text) in facts)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Icon(icon, size: 18, color: context.sonara.muted),
                          const SizedBox(width: 10),
                          Expanded(child: Text(text, style: context.text.bodyMedium)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(context);
                      await Clipboard.setData(ClipboardData(text: change.username));
                      navigator.pop();
                      messenger.showSnackBar(
                        SnackBar(content: Text('已複製 @${change.username}')),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('複製帳號'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                    onPressed: () => _openProfile(context),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: const Text('開啟 IG'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
