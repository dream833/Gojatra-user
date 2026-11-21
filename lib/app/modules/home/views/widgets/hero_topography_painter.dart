import 'package:flutter/material.dart';

class HeroTopographyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Subtle dark topographical contours
    final contourPaint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (double i = 0; i < 4; i++) {
      final path = Path();
      path.moveTo(0, h * (0.3 + i * 0.18));
      path.cubicTo(
        w * 0.25,
        h * (0.15 + i * 0.18),
        w * 0.65,
        h * (0.45 + i * 0.18),
        w,
        h * (0.25 + i * 0.18),
      );
      canvas.drawPath(path, contourPaint);
    }

    // Golden dotted route trajectory leading to the gold pin
    final goldDottedPaint = Paint()
      ..color = const Color(0xFFE5BC6A).withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final routePath = Path();
    routePath.moveTo(w * 0.45, h * 0.78);
    routePath.cubicTo(
      w * 0.68,
      h * 0.82,
      w * 0.78,
      h * 0.50,
      w * 0.88,
      h * 0.32,
    );

    // Draw dashed path
    for (double t = 0.0; t < 1.0; t += 0.05) {
      final p1 = _computeCubic(
        Offset(w * 0.45, h * 0.78),
        Offset(w * 0.68, h * 0.82),
        Offset(w * 0.78, h * 0.50),
        Offset(w * 0.88, h * 0.32),
        t,
      );
      final p2 = _computeCubic(
        Offset(w * 0.45, h * 0.78),
        Offset(w * 0.68, h * 0.82),
        Offset(w * 0.78, h * 0.50),
        Offset(w * 0.88, h * 0.32),
        t + 0.025,
      );
      canvas.drawLine(p1, p2, goldDottedPaint);
    }
  }

  Offset _computeCubic(Offset p0, Offset p1, Offset p2, Offset p3, double t) {
    final double u = 1 - t;
    final double tt = t * t;
    final double uu = u * u;
    final double uuu = uu * u;
    final double ttt = tt * t;

    double x = uuu * p0.dx;
    x += 3 * uu * t * p1.dx;
    x += 3 * u * tt * p2.dx;
    x += ttt * p3.dx;

    double y = uuu * p0.dy;
    y += 3 * uu * t * p1.dy;
    y += 3 * u * tt * p2.dy;
    y += ttt * p3.dy;

    return Offset(x, y);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
