import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/entities/follower.dart';
import '../../providers/follower_provider.dart';
import '../../widgets/common.dart';
import '../../widgets/state_views.dart';
import 'follower_change_tile.dart';
import 'follower_trend_chart.dart';

class FollowersPage extends ConsumerWidget {
  const FollowersPage({super.key});

  Future<void> _scan(BuildContext context, WidgetRef ref, {bool first = false}) async {
    final snap = await ref.read(followerScanProvider.notifier).scan();
    if (!context.mounted) return;
    if (snap == null) {
      final err = ref.read(followerScanProvider).error;
      showToast(context, err == null ? '掃描失敗' : _scanErrorText(err), error: true);
      return;
    }
    showToast(
      context,
      first
          ? '已建立第一份快照'
          : snap.lost == 0 && snap.gained == 0
              ? '掃描完成，沒有變化'
              : '掃描完成：新粉絲 ${snap.gained}，退追 ${snap.lost}',
    );
  }

  /// 409 代表 IG 沒綁定或登入失效。後端的說明是寫給 Bot 私訊用的，這裡補上要私訊誰。
  static String _scanErrorText(Object err) {
    final text = describeError(err);
    if (statusCodeOf(err) != 409) return text;
    final reason = text.split('，').first;
    return '$reason，請到 IG 私訊 Bot 帳號，傳送「login 你的帳號 密碼」';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(followerOverviewProvider);
    final demo = ref.watch(followerDemoModeProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: overviewAsync.when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
            error: e,
            onRetry: () => ref.invalidate(followerOverviewProvider),
          ),
          data: (overview) => RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(followerChangesProvider);
              ref.invalidate(followerOverviewProvider);
            await ref.read(followerOverviewProvider.future);
            },
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: PageHeading(
                    title: '粉絲動態',
                    trailing: demo
                        ? Padding(
                            padding: const EdgeInsets.only(bottom: 4, right: 4),
                            child: ActionChip(
                              avatar: const Icon(Icons.science_outlined, size: 16),
                              label: const Text('示範資料'),
                              tooltip: '關閉示範模式',
                              onPressed: () => ref
                                  .read(followerDemoModeProvider.notifier)
                                  .state = false,
                            ),
                          )
                        : null,
                  ),
                ),
                if (!overview.hasBaseline)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: MessageView(
                      icon: Icons.radar_rounded,
                      title: '先建立第一份粉絲快照',
                      body: overview.autoScanHours == null
                          ? '之後每次掃描都會和上一次比對，\n就能知道誰退追、誰新追蹤你。'
                          : '建立之後每 ${overview.autoScanHours} 小時會自動掃描一次，\n有人退追會由 Bot 私訊通知你。',
                      action: _ScanButton(
                        onScan: () => _scan(context, ref, first: true),
                      ),
                    ),
                  )
                else ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      child: _OverviewCard(
                        overview: overview,
                        onScan: () => _scan(context, ref),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: _ListControls()),
                  const _ChangeList(),
                  const SliverToBoxAdapter(child: SizedBox(height: 32)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanButton extends ConsumerWidget {
  final VoidCallback onScan;
  final bool compact;

  const _ScanButton({required this.onScan, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scanning = ref.watch(followerScanProvider).isLoading;
    return FilledButton.icon(
      style: compact
          ? FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            )
          : null,
      onPressed: scanning ? null : onScan,
      icon: scanning
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: context.colors.onSurface.withValues(alpha: 0.5),
              ),
            )
          : const Icon(Icons.radar_rounded, size: 18),
      label: Text(scanning ? '掃描中…' : '立即掃描'),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final FollowerOverview overview;
  final VoidCallback onScan;

  const _OverviewCard({required this.overview, required this.onScan});

  @override
  Widget build(BuildContext context) {
    final totals = overview.totalsWithin(30);
    final net = totals.gained - totals.lost;
    final count = overview.followerCount ?? overview.snapshots.last.followerCount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '粉絲',
                        style: context.text.labelLarge
                            ?.copyWith(color: context.sonara.muted),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            _formatCount(count),
                            style: context.text.displaySmall,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${net >= 0 ? '+' : '−'}${net.abs()}',
                            style: context.text.titleMedium?.copyWith(
                              color: net >= 0
                                  ? context.sonara.gained
                                  : context.sonara.lost,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '近 30 天淨變化',
                        style: context.text.labelSmall
                            ?.copyWith(color: context.sonara.subtle),
                      ),
                    ],
                  ),
                ),
                if (overview.followingCount != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '追蹤中',
                        style: context.text.labelLarge
                            ?.copyWith(color: context.sonara.muted),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatCount(overview.followingCount!),
                        style: context.text.titleLarge,
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 18),
            FollowerTrendChart(snapshots: overview.snapshots),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    label: '新粉絲',
                    value: '+${totals.gained}',
                    color: context.sonara.gained,
                    background: context.sonara.gainedContainer,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    label: '退追',
                    value: '−${totals.lost}',
                    color: context.sonara.lost,
                    background: context.sonara.lostContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.schedule_rounded, size: 16, color: context.sonara.subtle),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    overview.lastSnapshotAt == null
                        ? '尚未掃描'
                        : '上次掃描 ${DateFormatter.relative(overview.lastSnapshotAt!)}',
                    style: context.text.bodySmall
                        ?.copyWith(color: context.sonara.muted),
                  ),
                ),
                _ScanButton(onScan: onScan, compact: true),
              ],
            ),
            if (overview.autoScanHours != null) ...[
              const SizedBox(height: 8),
              Text(
                '每 ${overview.autoScanHours} 小時自動掃描，有人退追會由 Bot 私訊通知你',
                style: context.text.bodySmall
                    ?.copyWith(color: context.sonara.subtle),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _formatCount(int n) {
    if (n >= 100000) return '${(n / 1000).toStringAsFixed(0)}K';
    if (n >= 10000) return '${(n / 1000).toStringAsFixed(1)}K';
    final s = n.toString();
    return s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color background;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.text.labelSmall?.copyWith(color: color),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: context.text.titleLarge?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _ListControls extends ConsumerWidget {
  const _ListControls();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(followerTabProvider);
    final onlyMutual = ref.watch(followerOnlyMutualProvider);
    final changes = ref.watch(followerChangesProvider).valueOrNull ?? const [];
    final lostCount = changes.where((c) => c.type == FollowerChangeType.lost).length;
    final gainedCount = changes.length - lostCount;
    final mutualCount = changes
        .where((c) => c.type == FollowerChangeType.lost && c.isFollowingBack == true)
        .length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<FollowerChangeType>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: FollowerChangeType.lost,
                icon: const Icon(Icons.person_remove_outlined, size: 18),
                label: Text('退追 $lostCount'),
              ),
              ButtonSegment(
                value: FollowerChangeType.gained,
                icon: const Icon(Icons.person_add_alt_outlined, size: 18),
                label: Text('新粉絲 $gainedCount'),
              ),
            ],
            selected: {tab},
            onSelectionChanged: (s) =>
                ref.read(followerTabProvider.notifier).state = s.first,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) =>
                      ref.read(followerSearchProvider.notifier).state = v,
                  decoration: const InputDecoration(
                    hintText: '搜尋帳號或名稱',
                    prefixIcon: Icon(Icons.search_rounded, size: 20),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (tab == FollowerChangeType.lost) ...[
                const SizedBox(width: 8),
                FilterChip(
                  avatar: Icon(
                    Icons.swap_horiz_rounded,
                    size: 18,
                    color: onlyMutual ? context.sonara.warn : context.sonara.muted,
                  ),
                  label: Text('我仍追蹤 $mutualCount'),
                  selected: onlyMutual,
                  selectedColor: context.sonara.warnContainer,
                  onSelected: (v) =>
                      ref.read(followerOnlyMutualProvider.notifier).state = v,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ChangeList extends ConsumerWidget {
  const _ChangeList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupedFollowerChangesProvider);
    final tab = ref.watch(followerTabProvider);

    return groupsAsync.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(padding: EdgeInsets.all(40), child: LoadingView()),
      ),
      error: (e, _) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ErrorView(
            error: e,
            onRetry: () => ref.invalidate(followerChangesProvider),
          ),
        ),
      ),
      data: (groups) {
        if (groups.isEmpty) {
          final filtered = ref.watch(followerSearchProvider).trim().isNotEmpty ||
              (tab == FollowerChangeType.lost && ref.watch(followerOnlyMutualProvider));
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: MessageView(
                icon: filtered
                    ? Icons.search_off_rounded
                    : tab == FollowerChangeType.lost
                        ? Icons.sentiment_satisfied_alt_rounded
                        : Icons.hourglass_empty_rounded,
                tint: !filtered && tab == FollowerChangeType.lost
                    ? context.sonara.gained
                    : null,
                title: filtered
                    ? '找不到符合的帳號'
                    : tab == FollowerChangeType.lost
                        ? '沒有人退追'
                        : '還沒有新粉絲',
              ),
            ),
          );
        }

        final rows = <Widget>[];
        for (final g in groups) {
          rows.add(_DayHeader(day: g.day, count: g.items.length, tab: tab));
          for (final c in g.items) {
            rows.add(FollowerChangeTile(change: c));
          }
        }
        return SliverList.list(children: rows);
      },
    );
  }
}

class _DayHeader extends StatelessWidget {
  final DateTime day;
  final int count;
  final FollowerChangeType tab;

  const _DayHeader({required this.day, required this.count, required this.tab});

  @override
  Widget build(BuildContext context) {
    final color = tab == FollowerChangeType.lost
        ? context.sonara.lost
        : context.sonara.gained;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
      child: Row(
        children: [
          Text(
            DateFormatter.dayHeader(day),
            style: context.text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 8),
          Text(
            '${tab == FollowerChangeType.lost ? '−' : '+'}$count',
            style: context.text.labelLarge?.copyWith(color: color),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}
