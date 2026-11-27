import 'dart:math';

import 'package:flutter/material.dart';

/// Sonara 標誌：一個核心點與向右上擴散的聲納弧線。
class BrandMark extends StatelessWidget {
  final double size;
  final Color? color;

  const BrandMark({super.key, this.size = 48, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SonarPainter(c)),
    );
  }
}

class _SonarPainter extends CustomPainter {
  final Color color;

  _SonarPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final origin = Offset(s * 0.3, s * 0.7);

    canvas.drawCircle(origin, s * 0.1, Paint()..color = color);

    for (var i = 0; i < 3; i++) {
      final radius = s * (0.28 + i * 0.2);
      final paint = Paint()
        ..color = color.withValues(alpha: 1 - i * 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.075
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: origin, radius: radius),
        -pi / 2 + 0.12,
        pi / 2 - 0.24,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SonarPainter old) => old.color != color;
}
