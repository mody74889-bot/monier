import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class NubianHouseShell extends StatelessWidget {
  const NubianHouseShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _HousePainter(), child: child);
  }
}

class _HousePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final facade = RRect.fromRectAndRadius(
      Rect.fromLTWH(14, 62, size.width - 28, size.height - 70),
      const Radius.circular(4),
    );

    final shadow =
        Paint()
          ..color = Colors.black.withValues(alpha: .28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);
    canvas.drawRRect(facade.shift(const Offset(0, 18)), shadow);

    paint.color = AppColors.plaster;
    canvas.drawRRect(facade, paint);

    final texture =
        Paint()
          ..color = AppColors.wood.withValues(alpha: .055)
          ..strokeWidth = 1;
    for (var y = 88.0; y < size.height - 28; y += 19) {
      canvas.drawLine(Offset(26, y), Offset(size.width - 26, y + 7), texture);
    }

    paint.color = AppColors.turquoise;
    canvas.drawRect(Rect.fromLTWH(14, 88, size.width - 28, 10), paint);
    paint.color = AppColors.clay;
    for (var x = 19.0; x < size.width - 18; x += 28) {
      canvas.drawPath(
        Path()
          ..moveTo(x, 88)
          ..lineTo(x + 14, 104)
          ..lineTo(x + 28, 88)
          ..close(),
        paint,
      );
    }

    _paintSideBorder(canvas, size, 18);
    _paintSideBorder(canvas, size, size.width - 36);

    final doorWidth = size.width.clamp(280, 430).toDouble() * .34;
    final doorHeight = size.height * .16;
    final doorRect = Rect.fromLTWH(
      (size.width - doorWidth) / 2,
      size.height - doorHeight - 6,
      doorWidth,
      doorHeight,
    );
    paint.color = AppColors.wood;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        doorRect,
        topLeft: Radius.circular(doorWidth / 2),
        topRight: Radius.circular(doorWidth / 2),
      ),
      paint,
    );
    paint.color = AppColors.turquoise;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 7;
    canvas.drawArc(doorRect.inflate(10), 3.14159, 3.14159, false, paint);
    paint.color = AppColors.clay;
    paint.strokeWidth = 5;
    canvas.drawArc(doorRect.inflate(20), 3.14159, 3.14159, false, paint);
    paint.style = PaintingStyle.fill;
    paint.color = AppColors.gold;
    canvas.drawCircle(
      doorRect.centerLeft + Offset(doorWidth * .34, doorHeight * .18),
      5,
      paint,
    );
    canvas.drawCircle(
      doorRect.centerRight - Offset(doorWidth * .34, -doorHeight * .18),
      5,
      paint,
    );

    paint.color = AppColors.wood.withValues(alpha: .55);
    canvas.drawRect(Rect.fromLTWH(0, size.height - 16, size.width, 24), paint);
  }

  void _paintSideBorder(Canvas canvas, Size size, double x) {
    final paint = Paint()..style = PaintingStyle.fill;
    canvas.save();
    canvas.translate(x, 112);
    for (var y = 0.0; y < size.height - 170; y += 24) {
      paint.color = AppColors.turquoise;
      canvas.drawPath(
        Path()
          ..moveTo(0, y)
          ..lineTo(18, y + 12)
          ..lineTo(0, y + 24)
          ..close(),
        paint,
      );
      paint.color = AppColors.clay;
      canvas.drawPath(
        Path()
          ..moveTo(18, y)
          ..lineTo(0, y + 12)
          ..lineTo(18, y + 24)
          ..close(),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
