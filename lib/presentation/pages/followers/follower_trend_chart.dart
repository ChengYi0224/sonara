import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/follower.dart';

/// Follower 數量折線 + 每次快照的增減柱（上綠下紅），不依賴圖表套件。
class FollowerTrendChart extends StatelessWidget {
  final List<FollowerSnapshot> snapshots;
  final double height;

  const FollowerTrendChart({
    super.key,
    required this.snapshots,
    this.height = 120,
  });

  @override
  Widget build(BuildContext context) {
    if (snapshots.length < 2) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            '再掃描幾次就能看到趨勢',
            style: context.text.bodySmall?.copyWith(color: context.sonara.muted),
          ),
        ),
      );
    }
    return Semantics(
      label: '粉絲數趨勢，從 ${snapshots.first.followerCount} 到 ${snapshots.last.followerCount}',
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _TrendPainter(
            snapshots: snapshots,
            line: context.colors.primary,
            gained: context.sonara.gained,
            lost: context.sonara.lost,
            grid: context.sonara.hairline,
          ),
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  final List<FollowerSnapshot> snapshots;
  final Color line;
  final Color gained;
  final Color lost;
  final Color grid;

  _TrendPainter({
    required this.snapshots,
    required this.line,
    required this.gained,
    required this.lost,
    required this.grid,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const barZone = 26.0;
    const gap = 8.0;
    final lineHeight = size.height - barZone - gap;
    final n = snapshots.length;
    final dx = size.width / (n - 1);

    // 折線區
    final counts = snapshots.map((s) => s.followerCount).toList();
    final minC = counts.reduce((a, b) => a < b ? a : b).toDouble();
    final maxC = counts.reduce((a, b) => a > b ? a : b).toDouble();
    final span = (maxC - minC).abs() < 1 ? 1.0 : maxC - minC;
    double yFor(int c) => 6 + (1 - (c - minC) / span) * (lineHeight - 12);

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final f in [0.0, 0.5, 1.0]) {
      final y = 6 + f * (lineHeight - 12);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final path = Path();
    for (var i = 0; i < n; i++) {
      final p = Offset(i * dx, yFor(counts[i]));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        // 平滑曲線：以水平中點做控制點
        final prev = Offset((i - 1) * dx, yFor(counts[i - 1]));
        final midX = (prev.dx + p.dx) / 2;
        path.cubicTo(midX, prev.dy, midX, p.dy, p.dx, p.dy);
      }
    }

    final fill = Path.from(path)
      ..lineTo(size.width, lineHeight)
      ..lineTo(0, lineHeight)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [line.withValues(alpha: 0.22), line.withValues(alpha: 0.0)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, lineHeight)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final last = Offset((n - 1) * dx, yFor(counts.last));
    canvas.drawCircle(last, 5, Paint()..color = line);
    canvas.drawCircle(last, 2.2, Paint()..color = Colors.white);

    // 增減柱區：基準線在中間，新增往上、流失往下
    final baseY = size.height - barZone / 2;
    final maxDelta = snapshots
        .map((s) => s.gained > s.lost ? s.gained : s.lost)
        .fold<int>(1, (a, b) => a > b ? a : b);
    final half = barZone / 2 - 1;
    final barW = (dx * 0.5).clamp(2.0, 8.0);
    final gainedPaint = Paint()..color = gained;
    final lostPaint = Paint()..color = lost;
    canvas.drawLine(
      Offset(0, baseY),
      Offset(size.width, baseY),
      gridPaint,
    );
    for (var i = 0; i < n; i++) {
      final x = i * dx;
      final s = snapshots[i];
      if (s.gained > 0) {
        final h = half * s.gained / maxDelta;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - barW / 2, baseY - h, barW, h),
            const Radius.circular(2),
          ),
          gainedPaint,
        );
      }
      if (s.lost > 0) {
        final h = half * s.lost / maxDelta;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - barW / 2, baseY, barW, h),
            const Radius.circular(2),
          ),
          lostPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.snapshots != snapshots || old.line != line;
}
