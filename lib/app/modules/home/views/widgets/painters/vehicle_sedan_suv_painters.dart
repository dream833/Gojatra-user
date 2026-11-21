import 'package:flutter/material.dart';

// =============================================================================
// 1. GO SEDAN (Facing LEFT: Sleek 3-box sedan with distinct trunk & wheel arches)
// =============================================================================
class SedanPainter extends CustomPainter {
  final Color color;
  SedanPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final detailPaint = Paint()
      ..color = color.withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Geometry parameters - proportional, sleek, low center of gravity
    final wheelY = h * 0.80;
    final wheelR = h * 0.14;
    final archR = wheelR * 1.25;
    final frontX = w * 0.23;
    final rearX = w * 0.77;

    // --- CONTINUOUS CAR BODY OUTLINE WITH WHEEL ARCHES ---
    final body = Path();
    body.moveTo(w * 0.05, wheelY); // Front lower chin

    // Front wheel arch
    body.lineTo(frontX - archR, wheelY);
    body.arcToPoint(
      Offset(frontX + archR, wheelY),
      radius: Radius.circular(archR),
      clockwise: true,
    );

    // Rocker panel between wheels
    body.lineTo(rearX - archR, wheelY);

    // Rear wheel arch
    body.arcToPoint(
      Offset(rearX + archR, wheelY),
      radius: Radius.circular(archR),
      clockwise: true,
    );

    // Rear lower bumper
    body.lineTo(w * 0.94, wheelY);
    body.quadraticBezierTo(w * 0.96, wheelY - 2, w * 0.95, h * 0.64);

    // Rear taillight corner
    body.lineTo(w * 0.94, h * 0.58);

    // Distinct horizontal trunk deck (boot)
    body.lineTo(w * 0.82, h * 0.58);

    // Fastback rear glass sloping up to roof
    body.lineTo(w * 0.68, h * 0.38);

    // Smooth coupe roofline forward
    body.lineTo(w * 0.44, h * 0.38);

    // Raked front windshield sloping down to hood
    body.lineTo(w * 0.28, h * 0.56);

    // Sleek low aerodynamic hood forward
    body.quadraticBezierTo(w * 0.16, h * 0.58, w * 0.06, h * 0.64);

    // Front nose / bumper curving down to chin
    body.quadraticBezierTo(w * 0.04, h * 0.72, w * 0.05, wheelY);
    body.close();

    canvas.drawPath(body, strokePaint);

    // --- WHEELS ---
    final frontWheel = Offset(frontX, wheelY);
    final rearWheel = Offset(rearX, wheelY);

    canvas.drawCircle(frontWheel, wheelR, strokePaint);
    canvas.drawCircle(frontWheel, wheelR * 0.52, detailPaint);
    canvas.drawCircle(frontWheel, 1.2, fillPaint);

    canvas.drawCircle(rearWheel, wheelR, strokePaint);
    canvas.drawCircle(rearWheel, wheelR * 0.52, detailPaint);
    canvas.drawCircle(rearWheel, 1.2, fillPaint);

    // --- WINDOWS (Dual door windows with B-pillar) ---
    // Front door window
    final frontWindow = Path()
      ..moveTo(w * 0.31, h * 0.55)
      ..lineTo(w * 0.43, h * 0.41)
      ..lineTo(w * 0.53, h * 0.41)
      ..lineTo(w * 0.53, h * 0.55)
      ..close();
    canvas.drawPath(frontWindow, detailPaint);

    // Rear door window
    final rearWindow = Path()
      ..moveTo(w * 0.56, h * 0.41)
      ..lineTo(w * 0.66, h * 0.41)
      ..lineTo(w * 0.78, h * 0.55)
      ..lineTo(w * 0.56, h * 0.55)
      ..close();
    canvas.drawPath(rearWindow, detailPaint);

    // --- HEADLIGHT & TAILLIGHT ACCENTS ---
    canvas.drawCircle(Offset(w * 0.08, h * 0.63), 1.8, strokePaint);
    canvas.drawCircle(Offset(w * 0.92, h * 0.60), 1.8, strokePaint);

    // Door seam line & handle
    canvas.drawLine(Offset(w * 0.545, h * 0.55), Offset(w * 0.545, wheelY - 2), detailPaint);
    canvas.drawLine(Offset(w * 0.44, h * 0.60), Offset(w * 0.48, h * 0.60), detailPaint);
  }

  @override
  bool shouldRepaint(covariant SedanPainter oldDelegate) => oldDelegate.color != color;
}

// =============================================================================
// 2. GO PREMIUM (Facing LEFT: Luxury SUV / Crossover with Roof Rails & 3 Windows)
// =============================================================================
class PremiumSedanPainter extends CustomPainter {
  final Color color;
  PremiumSedanPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final detailPaint = Paint()
      ..color = color.withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Geometry parameters - proportional luxury SUV
    final wheelY = h * 0.80;
    final wheelR = h * 0.15;
    final archR = wheelR * 1.25;
    final frontX = w * 0.24;
    final rearX = w * 0.76;

    // --- CONTINUOUS SUV BODY OUTLINE ---
    final body = Path();
    body.moveTo(w * 0.06, wheelY);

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

    // Rear bumper & tailgate
    body.lineTo(w * 0.92, wheelY);
    body.quadraticBezierTo(w * 0.95, wheelY - 2, w * 0.94, h * 0.64);

    // Upright SUV tailgate up to roof
    body.lineTo(w * 0.88, h * 0.35);

    // Long flat SUV roof forward
    body.lineTo(w * 0.44, h * 0.35);

    // Windshield sloping down to hood
    body.lineTo(w * 0.28, h * 0.54);

    // High bold hood forward
    body.quadraticBezierTo(w * 0.16, h * 0.56, w * 0.06, h * 0.62);

    // Front upright grille & bumper curving to chin
    body.quadraticBezierTo(w * 0.05, h * 0.70, w * 0.06, wheelY);
    body.close();

    canvas.drawPath(body, strokePaint);

    // --- ROOF RAILS ---
    final railY = h * 0.29;
    // Horizontal rail bar
    canvas.drawLine(Offset(w * 0.46, railY), Offset(w * 0.84, railY), strokePaint);
    // Front and rear mounting stanchions
    canvas.drawLine(Offset(w * 0.48, railY), Offset(w * 0.48, h * 0.35), detailPaint);
    canvas.drawLine(Offset(w * 0.82, railY), Offset(w * 0.82, h * 0.35), detailPaint);

    // --- WHEELS ---
    final frontWheel = Offset(frontX, wheelY);
    final rearWheel = Offset(rearX, wheelY);

    canvas.drawCircle(frontWheel, wheelR, strokePaint);
    canvas.drawCircle(frontWheel, wheelR * 0.52, detailPaint);
    canvas.drawCircle(frontWheel, 1.2, fillPaint);

    canvas.drawCircle(rearWheel, wheelR, strokePaint);
    canvas.drawCircle(rearWheel, wheelR * 0.52, detailPaint);
    canvas.drawCircle(rearWheel, 1.2, fillPaint);

    // --- 3 SIDE WINDOWS (Front, Rear, Quarter glass) ---
    // 1. Front window
    final win1 = Path()
      ..moveTo(w * 0.32, h * 0.53)
      ..lineTo(w * 0.44, h * 0.39)
      ..lineTo(w * 0.51, h * 0.39)
      ..lineTo(w * 0.51, h * 0.53)
      ..close();
    canvas.drawPath(win1, detailPaint);

    // 2. Rear window
    final win2 = Path()
      ..moveTo(w * 0.54, h * 0.39)
      ..lineTo(w * 0.69, h * 0.39)
      ..lineTo(w * 0.69, h * 0.53)
      ..lineTo(w * 0.54, h * 0.53)
      ..close();
    canvas.drawPath(win2, detailPaint);

    // 3. Quarter glass window
    final win3 = Path()
      ..moveTo(w * 0.72, h * 0.39)
      ..lineTo(w * 0.84, h * 0.39)
      ..lineTo(w * 0.85, h * 0.53)
      ..lineTo(w * 0.72, h * 0.53)
      ..close();
    canvas.drawPath(win3, detailPaint);

    // Headlight & Taillight
    canvas.drawCircle(Offset(w * 0.09, h * 0.61), 1.8, strokePaint);
    canvas.drawCircle(Offset(w * 0.91, h * 0.62), 1.8, strokePaint);
  }

  @override
  bool shouldRepaint(covariant PremiumSedanPainter oldDelegate) => oldDelegate.color != color;
}

// =============================================================================
// 3. GO INTERCITY / SUV TOURING (Facing LEFT: Long-distance touring vehicle)
// =============================================================================
class SuvPainter extends CustomPainter {
  final Color color;
  SuvPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final premium = PremiumSedanPainter(color: color);
    premium.paint(canvas, size);

    final w = size.width;
    final h = size.height;

    // Touring luggage carrier on roof
    final rackPaint = Paint()
      ..color = color.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    final rackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.52, h * 0.20, w * 0.26, h * 0.06),
      const Radius.circular(2),
    );
    canvas.drawRRect(rackRect, rackPaint);
  }

  @override
  bool shouldRepaint(covariant SuvPainter oldDelegate) => oldDelegate.color != color;
}
