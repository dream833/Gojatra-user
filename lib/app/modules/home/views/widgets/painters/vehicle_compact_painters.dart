import 'package:flutter/material.dart';

// =============================================================================
// 1. SCOOTER / GO BIKE (Facing LEFT: Sleek Vespa Apron, Seat & Dual Alloy Wheels)
// =============================================================================
class ScooterPainter extends CustomPainter {
  final Color color;
  ScooterPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final detailPaint = Paint()
      ..color = color.withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // --- WHEELS ---
    final wheelRadius = h * 0.16;
    final wheelY = h * 0.80;
    final leftWheel = Offset(w * 0.22, wheelY);
    final rightWheel = Offset(w * 0.78, wheelY);

    canvas.drawCircle(leftWheel, wheelRadius, strokePaint);
    canvas.drawCircle(leftWheel, wheelRadius * 0.50, detailPaint);
    canvas.drawCircle(leftWheel, 1.2, fillPaint);

    canvas.drawCircle(rightWheel, wheelRadius, strokePaint);
    canvas.drawCircle(rightWheel, wheelRadius * 0.50, detailPaint);
    canvas.drawCircle(rightWheel, 1.2, fillPaint);

    // Front steering fork
    canvas.drawLine(leftWheel, Offset(w * 0.28, h * 0.32), strokePaint);

    // Handlebar & Mirror
    canvas.drawLine(Offset(w * 0.22, h * 0.30), Offset(w * 0.32, h * 0.30), strokePaint);
    canvas.drawLine(Offset(w * 0.27, h * 0.30), Offset(w * 0.25, h * 0.16), detailPaint);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.25, h * 0.15), width: 4.5, height: 3.5),
      detailPaint,
    );

    // Headlight
    canvas.drawCircle(Offset(w * 0.21, h * 0.30), 2.0, fillPaint);

    // Front apron shield
    final apron = Path()
      ..moveTo(w * 0.28, h * 0.34)
      ..quadraticBezierTo(w * 0.17, h * 0.46, w * 0.14, h * 0.60)
      ..quadraticBezierTo(w * 0.14, h * 0.72, w * 0.24, h * 0.76);
    canvas.drawPath(apron, strokePaint);

    // Step-through floorboard
    canvas.drawLine(Offset(w * 0.24, h * 0.76), Offset(w * 0.52, h * 0.76), strokePaint);

    // Rear body cowl
    final rearBody = Path()
      ..moveTo(w * 0.52, h * 0.76)
      ..quadraticBezierTo(w * 0.55, h * 0.56, w * 0.62, h * 0.54)
      ..lineTo(w * 0.84, h * 0.54)
      ..quadraticBezierTo(w * 0.92, h * 0.58, w * 0.90, h * 0.72)
      ..lineTo(w * 0.80, h * 0.76);
    canvas.drawPath(rearBody, strokePaint);

    // Seat cushion
    final seat = Path()
      ..moveTo(w * 0.50, h * 0.48)
      ..lineTo(w * 0.82, h * 0.46)
      ..quadraticBezierTo(w * 0.86, h * 0.48, w * 0.82, h * 0.54)
      ..lineTo(w * 0.52, h * 0.54)
      ..close();
    canvas.drawPath(seat, strokePaint);
    canvas.drawPath(seat, Paint()..color = color.withOpacity(0.12)..style = PaintingStyle.fill);

    // Grab rail
    canvas.drawArc(
      Rect.fromLTWH(w * 0.80, h * 0.43, w * 0.08, h * 0.10),
      -1.57,
      3.14,
      false,
      detailPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ScooterPainter oldDelegate) => oldDelegate.color != color;
}

// =============================================================================
// 2. AUTO RICKSHAW / GO AUTO (Facing LEFT: 3 Wheels, Canopy, Open Doorway)
// =============================================================================
class AutoRickshawPainter extends CustomPainter {
  final Color color;
  AutoRickshawPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final detailPaint = Paint()
      ..color = color.withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final wheelRadius = h * 0.16;
    final wheelY = h * 0.80;
    final frontWheel = Offset(w * 0.20, wheelY);
    final rearWheel = Offset(w * 0.78, wheelY);

    canvas.drawCircle(frontWheel, wheelRadius, strokePaint);
    canvas.drawCircle(frontWheel, wheelRadius * 0.50, detailPaint);
    canvas.drawCircle(frontWheel, 1.2, fillPaint);

    canvas.drawCircle(rearWheel, wheelRadius, strokePaint);
    canvas.drawCircle(rearWheel, wheelRadius * 0.50, detailPaint);
    canvas.drawCircle(rearWheel, 1.2, fillPaint);

    // Front nose & windshield
    final frontNose = Path()
      ..moveTo(w * 0.18, h * 0.62)
      ..lineTo(w * 0.24, h * 0.48)
      ..lineTo(w * 0.32, h * 0.26);
    canvas.drawPath(frontNose, strokePaint);

    // Headlight
    canvas.drawCircle(Offset(w * 0.17, h * 0.60), 2.0, fillPaint);

    // Soft canopy roof
    final roof = Path()
      ..moveTo(w * 0.30, h * 0.26)
      ..lineTo(w * 0.83, h * 0.26)
      ..quadraticBezierTo(w * 0.90, h * 0.28, w * 0.89, h * 0.52)
      ..lineTo(w * 0.89, wheelY - 2);
    canvas.drawPath(roof, strokePaint);

    // Floorboard
    canvas.drawLine(Offset(w * 0.32, wheelY), Offset(w * 0.66, wheelY), strokePaint);

    // Open passenger doorway cutout
    final door = Path()
      ..moveTo(w * 0.44, h * 0.46)
      ..lineTo(w * 0.44, h * 0.72)
      ..lineTo(w * 0.66, h * 0.72)
      ..lineTo(w * 0.66, h * 0.46);
    canvas.drawPath(door, detailPaint);

    // Windshield frame
    final windshield = Path()
      ..moveTo(w * 0.25, h * 0.48)
      ..lineTo(w * 0.33, h * 0.28)
      ..lineTo(w * 0.42, h * 0.28)
      ..lineTo(w * 0.37, h * 0.48)
      ..close();
    canvas.drawPath(windshield, detailPaint);
  }

  @override
  bool shouldRepaint(covariant AutoRickshawPainter oldDelegate) => oldDelegate.color != color;
}

// =============================================================================
// 3. GO MINI / COMPACT HATCHBACK (Facing LEFT: Sleek Compact Hatchback)
// =============================================================================
class HatchbackPainter extends CustomPainter {
  final Color color;
  HatchbackPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final detailPaint = Paint()
      ..color = color.withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Sleek realistic geometry: low center of gravity, proportional wheels
    final wheelY = h * 0.80;
    final wheelR = h * 0.14;
    final archR = wheelR * 1.25;
    final frontX = w * 0.25;
    final rearX = w * 0.75;

    // --- SLEEK HATCHBACK BODY OUTLINE ---
    final body = Path();
    body.moveTo(w * 0.06, wheelY); // Front chin

    // Front wheel arch
    body.lineTo(frontX - archR, wheelY);
    body.arcToPoint(
      Offset(frontX + archR, wheelY),
      radius: Radius.circular(archR),
      clockwise: true,
    );

    // Rocker panel
    body.lineTo(rearX - archR, wheelY);

    // Rear wheel arch
    body.arcToPoint(
      Offset(rearX + archR, wheelY),
      radius: Radius.circular(archR),
      clockwise: true,
    );

    // Rear lower bumper
    body.lineTo(w * 0.93, wheelY);
    body.quadraticBezierTo(w * 0.95, wheelY - 4, w * 0.93, h * 0.62);

    // Hatchback slope up to roof spoiler
    body.lineTo(w * 0.74, h * 0.26);

    // Roofline forward
    body.lineTo(w * 0.40, h * 0.26);

    // Windshield sloping down to sleek low hood
    body.lineTo(w * 0.24, h * 0.48);

    // Sleek sloping hood forward to rounded nose
    body.quadraticBezierTo(w * 0.12, h * 0.50, w * 0.05, h * 0.58);

    // Front nose curving down to chin
    body.quadraticBezierTo(w * 0.04, h * 0.70, w * 0.06, wheelY);
    body.close();

    canvas.drawPath(body, strokePaint);

    // --- WHEELS ---
    final frontWheel = Offset(frontX, wheelY);
    final rearWheel = Offset(rearX, wheelY);

    canvas.drawCircle(frontWheel, wheelR, strokePaint);
    canvas.drawCircle(frontWheel, wheelR * 0.50, detailPaint);
    canvas.drawCircle(frontWheel, 1.2, fillPaint);

    canvas.drawCircle(rearWheel, wheelR, strokePaint);
    canvas.drawCircle(rearWheel, wheelR * 0.50, detailPaint);
    canvas.drawCircle(rearWheel, 1.2, fillPaint);

    // --- WINDOWS (Dual door windows with B-pillar) ---
    final frontWindow = Path()
      ..moveTo(w * 0.27, h * 0.48)
      ..lineTo(w * 0.40, h * 0.30)
      ..lineTo(w * 0.51, h * 0.30)
      ..lineTo(w * 0.51, h * 0.48)
      ..close();
    canvas.drawPath(frontWindow, detailPaint);

    final rearWindow = Path()
      ..moveTo(w * 0.54, h * 0.30)
      ..lineTo(w * 0.71, h * 0.30)
      ..lineTo(w * 0.74, h * 0.48)
      ..lineTo(w * 0.54, h * 0.48)
      ..close();
    canvas.drawPath(rearWindow, detailPaint);

    // Headlight & Taillight
    canvas.drawCircle(Offset(w * 0.09, h * 0.56), 2.0, strokePaint);
    canvas.drawCircle(Offset(w * 0.91, h * 0.58), 1.8, strokePaint);
  }

  @override
  bool shouldRepaint(covariant HatchbackPainter oldDelegate) => oldDelegate.color != color;
}

// =============================================================================
// 4. GO AC / AC HATCHBACK (Identical Hatchback + Vector Snowflake at Top Right)
// =============================================================================
class AcHatchbackPainter extends CustomPainter {
  final Color color;
  AcHatchbackPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Paint identical Hatchback
    final hatchback = HatchbackPainter(color: color);
    hatchback.paint(canvas, size);

    // 2. Crisp Vector Snowflake at top right (above rear roof)
    final w = size.width;
    final h = size.height;

    final snowPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final center = Offset(w * 0.78, h * 0.18);
    final armLen = h * 0.12;

    for (int i = 0; i < 3; i++) {
      final dx = armLen * (i == 0 ? 1 : (i == 1 ? 0.5 : -0.5));
      final dy = armLen * (i == 0 ? 0 : 0.866025);

      canvas.drawLine(center - Offset(dx, dy), center + Offset(dx, dy), snowPaint);

      for (final sign in [-1, 1]) {
        final tip = center + Offset(dx * sign, dy * sign);
        final normalX = -dy * 0.45;
        final normalY = dx * 0.45;

        canvas.drawLine(tip, tip - Offset(dx * sign * 0.3, dy * sign * 0.3) + Offset(normalX, normalY), snowPaint);
        canvas.drawLine(tip, tip - Offset(dx * sign * 0.3, dy * sign * 0.3) - Offset(normalX, normalY), snowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant AcHatchbackPainter oldDelegate) => oldDelegate.color != color;
}

// =============================================================================
// 5. GO PARCEL (Scooter with courier delivery box on rear rack)
// =============================================================================
class ParcelPainter extends CustomPainter {
  final Color color;
  ParcelPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final scooter = ScooterPainter(color: color);
    scooter.paint(canvas, size);

    final w = size.width;
    final h = size.height;

    final boxPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final boxRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.62, h * 0.22, w * 0.24, h * 0.26),
      const Radius.circular(3),
    );
    canvas.drawRRect(boxRect, boxPaint);
    canvas.drawRRect(boxRect, Paint()..color = color.withOpacity(0.12)..style = PaintingStyle.fill);
    canvas.drawLine(Offset(w * 0.74, h * 0.22), Offset(w * 0.74, h * 0.48), boxPaint..strokeWidth = 1.2);
  }

  @override
  bool shouldRepaint(covariant ParcelPainter oldDelegate) => oldDelegate.color != color;
}
