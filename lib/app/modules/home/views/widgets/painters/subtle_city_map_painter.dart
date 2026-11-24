import 'package:flutter/material.dart';

/// Custom Painter for Low-Contrast Light City Map Canvas (Used as fallback/offline map)
class SubtleCityMapPainter extends CustomPainter {
  const SubtleCityMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // --- 1. WATER BODIES (Mist Blue #DCEAF0) ---
    final waterPaint = Paint()
      ..color = const Color(0xFFDCEAF0)
      ..style = PaintingStyle.fill;

    // Lake on top right
    final lakePath = Path()
      ..moveTo(w * 0.78, 0)
      ..cubicTo(w * 0.82, h * 0.12, w * 0.94, h * 0.18, w, h * 0.20)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(lakePath, waterPaint);

    // Subtle pond on bottom left
    final pondPath = Path()
      ..moveTo(0, h * 0.70)
      ..cubicTo(w * 0.12, h * 0.72, w * 0.18, h * 0.88, 0, h * 0.96)
      ..close();
    canvas.drawPath(pondPath, waterPaint);

    // --- 2. PARKS & GREEN BELTS (Pale Sage #E5EEDD) ---
    final parkPaint = Paint()
      ..color = const Color(0xFFE5EEDD)
      ..style = PaintingStyle.fill;

    // Top left park
    final park1 = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.26, 0)
      ..cubicTo(w * 0.22, h * 0.16, w * 0.12, h * 0.22, 0, h * 0.24)
      ..close();
    canvas.drawPath(park1, parkPaint);

    // Mid-right park
    final park2 = Path()
      ..moveTo(w * 0.72, h * 0.65)
      ..cubicTo(w * 0.80, h * 0.60, w * 0.92, h * 0.68, w, h * 0.64)
      ..lineTo(w, h * 0.85)
      ..cubicTo(w * 0.88, h * 0.88, w * 0.76, h * 0.80, w * 0.72, h * 0.65)
      ..close();
    canvas.drawPath(park2, parkPaint);

    // --- 3. CITY ROAD GRID (Subtle Warm Grey #E5E0D5) ---
    final mainRoadPaint = Paint()
      ..color = const Color(0xFFE5E0D5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.0
      ..strokeCap = StrokeCap.round;

    final roadCenterline = Paint()
      ..color = const Color(0xFFFAF8F5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    final secondaryRoadPaint = Paint()
      ..color = const Color(0xFFEAE5DC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    // Primary diagonal highway
    final mainHighway = Path()
      ..moveTo(-10, h * 0.40)
      ..cubicTo(w * 0.35, h * 0.48, w * 0.65, h * 0.38, w + 10, h * 0.55);
    canvas.drawPath(mainHighway, mainRoadPaint);
    canvas.drawPath(mainHighway, roadCenterline);

    // Major vertical avenue
    final avenue = Path()
      ..moveTo(w * 0.46, -10)
      ..cubicTo(w * 0.48, h * 0.40, w * 0.44, h * 0.70, w * 0.50, h + 10);
    canvas.drawPath(avenue, mainRoadPaint);
    canvas.drawPath(avenue, roadCenterline);

    // Secondary connecting streets
    final street1 = Path()
      ..moveTo(w * 0.15, -10)
      ..lineTo(w * 0.28, h + 10);
    canvas.drawPath(street1, secondaryRoadPaint);

    final street2 = Path()
      ..moveTo(w * 0.75, -10)
      ..cubicTo(w * 0.72, h * 0.45, w * 0.70, h * 0.75, w * 0.68, h + 10);
    canvas.drawPath(street2, secondaryRoadPaint);

    final street3 = Path()
      ..moveTo(-10, h * 0.18)
      ..lineTo(w + 10, h * 0.22);
    canvas.drawPath(street3, secondaryRoadPaint);

    final street4 = Path()
      ..moveTo(-10, h * 0.75)
      ..cubicTo(w * 0.40, h * 0.72, w * 0.70, h * 0.85, w + 10, h * 0.80);
    canvas.drawPath(street4, secondaryRoadPaint);

    final street5 = Path()
      ..moveTo(w * 0.25, h * 0.45)
      ..lineTo(w * 0.55, h * 0.20);
    canvas.drawPath(street5, secondaryRoadPaint);

    // Subtle building blocks (pale stone #ECE8E0)
    final blockPaint = Paint()
      ..color = const Color(0xFFEBE6DC).withOpacity(0.5)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.28, h * 0.12, w * 0.14, h * 0.10),
        const Radius.circular(4),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.52, h * 0.55, w * 0.15, h * 0.12),
        const Radius.circular(4),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.10, h * 0.52, w * 0.12, h * 0.12),
        const Radius.circular(4),
      ),
      blockPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
