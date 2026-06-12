import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class NubianBorder extends StatelessWidget {
  const NubianBorder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.plaster,
        border: Border.all(color: AppColors.wood, width: 2),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: child),
          const Positioned(top: 0, left: 0, right: 0, child: MotifStrip()),
          const Positioned(bottom: 0, left: 0, right: 0, child: MotifStrip()),
          const Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            child: RotatedBox(quarterTurns: 1, child: MotifStrip()),
          ),
          const Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            child: RotatedBox(quarterTurns: 1, child: MotifStrip()),
          ),
        ],
      ),
    );
  }
}

class MotifStrip extends StatelessWidget {
  const MotifStrip({super.key, this.height = 18});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(painter: _MotifPainter()),
    );
  }
}

class NubianMark extends StatelessWidget {
  const NubianMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _MarkPainter()),
    );
  }
}

class _MotifPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    const step = 24.0;

    for (var x = -step; x < size.width + step; x += step) {
      paint.color = AppColors.turquoise;
      canvas.drawPath(
        Path()
          ..moveTo(x, 0)
          ..lineTo(x + step / 2, size.height)
          ..lineTo(x + step, 0)
          ..close(),
        paint,
      );
      paint.color = AppColors.clay;
      canvas.drawPath(
        Path()
          ..moveTo(x + step / 2, 0)
          ..lineTo(x + step, size.height)
          ..lineTo(x + step * 1.5, 0)
          ..close(),
        paint,
      );
      paint.color = AppColors.gold;
      canvas.drawCircle(Offset(x + step, size.height / 2), 3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()..style = PaintingStyle.fill;
    final radius = size.shortestSide / 2;

    paint.color = AppColors.wood;
    canvas.drawCircle(center, radius * .72, paint);
    for (var i = 0; i < 8; i++) {
      final angle = i * .785;
      paint.color = i.isEven ? AppColors.turquoise : AppColors.clay;
      final p1 = Offset(
        center.dx + radius * .95 * math.cos(angle),
        center.dy + radius * .95 * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + radius * .48 * math.cos(angle + .22),
        center.dy + radius * .48 * math.sin(angle + .22),
      );
      final p3 = Offset(
        center.dx + radius * .48 * math.cos(angle - .22),
        center.dy + radius * .48 * math.sin(angle - .22),
      );
      canvas.drawPath(Path()..addPolygon([p1, p2, p3], true), paint);
    }
    paint.color = AppColors.gold;
    canvas.drawCircle(center, radius * .22, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
