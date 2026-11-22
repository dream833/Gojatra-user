import 'package:flutter/material.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';

// =============================================================================
// VECTOR ILLUSTRATION 1: COUPON TICKET WITH % AND GOLD CELEBRATION SPARKLES
// =============================================================================
class TicketIllustrationPainter extends CustomPainter {
  const TicketIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokePaint = Paint()
      ..color = Colors.white.withOpacity(0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final dashPaint = Paint()
      ..color = Colors.white.withOpacity(0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final goldSparklePaint = Paint()
      ..color = const Color(0xFFEAD188) // Champagne Gold Sparkles
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    // 1. Draw 3 Gold Celebration Sparkle Rays above ticket
    canvas.drawLine(Offset(w * 0.70, h * 0.08), Offset(w * 0.70, h * 0.16), goldSparklePaint);
    canvas.drawLine(Offset(w * 0.60, h * 0.10), Offset(w * 0.64, h * 0.17), goldSparklePaint);
    canvas.drawLine(Offset(w * 0.80, h * 0.10), Offset(w * 0.76, h * 0.17), goldSparklePaint);

    // 2. Angled Ticket Body Outline
    final ticket = Path();
    ticket.moveTo(w * 0.15, h * 0.58);
    ticket.lineTo(w * 0.65, h * 0.38);
    ticket.arcToPoint(
      Offset(w * 0.72, h * 0.52),
      radius: const Radius.circular(8),
      clockwise: false,
    );
    ticket.lineTo(w * 0.88, h * 0.45);
    ticket.lineTo(w * 0.75, h * 0.78);
    ticket.arcToPoint(
      Offset(w * 0.68, h * 0.64),
      radius: const Radius.circular(8),
      clockwise: false,
    );
    ticket.lineTo(w * 0.25, h * 0.81);
    ticket.close();

    canvas.drawPath(ticket, strokePaint);

    // 3. Ticket Tear Dashed Line
    canvas.drawLine(Offset(w * 0.38, h * 0.49), Offset(w * 0.44, h * 0.73), dashPaint);

    // 4. Large "%" Symbol in Ticket Center
    canvas.drawLine(Offset(w * 0.68, h * 0.49), Offset(w * 0.55, h * 0.67), strokePaint);
    canvas.drawCircle(Offset(w * 0.57, h * 0.52), 2.2, strokePaint);
    canvas.drawCircle(Offset(w * 0.66, h * 0.64), 2.2, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =============================================================================
// VECTOR ILLUSTRATION 2: FRONT-VIEW CAR WITH GREEN SPARKLES
// =============================================================================
class FrontCarIllustrationPainter extends CustomPainter {
  const FrontCarIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final carPaint = Paint()
      ..color = AppColors.deepForestGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = AppColors.deepForestGreen
      ..style = PaintingStyle.fill;

    // 1. Sparkle rays above right mirror
    canvas.drawLine(Offset(w * 0.72, h * 0.10), Offset(w * 0.72, h * 0.22), carPaint);
    canvas.drawLine(Offset(w * 0.82, h * 0.15), Offset(w * 0.77, h * 0.25), carPaint);
    canvas.drawLine(Offset(w * 0.62, h * 0.15), Offset(w * 0.67, h * 0.25), carPaint);

    // 2. Windshield & Cabin Roof
    final cabin = Path();
    cabin.moveTo(w * 0.24, h * 0.52);
    cabin.lineTo(w * 0.32, h * 0.36);
    cabin.quadraticBezierTo(w * 0.50, h * 0.34, w * 0.68, h * 0.36);
    cabin.lineTo(w * 0.76, h * 0.52);
    cabin.close();
    canvas.drawPath(cabin, carPaint);

    // 3. Lower Car Body & Bumper
    final body = Path();
    body.moveTo(w * 0.16, h * 0.52);
    body.quadraticBezierTo(w * 0.50, h * 0.49, w * 0.84, h * 0.52);
    body.quadraticBezierTo(w * 0.90, h * 0.62, w * 0.86, h * 0.80);
    body.lineTo(w * 0.14, h * 0.80);
    body.quadraticBezierTo(w * 0.10, h * 0.62, w * 0.16, h * 0.52);
    canvas.drawPath(body, carPaint);

    // 4. Dual Headlights
    canvas.drawCircle(Offset(w * 0.25, h * 0.66), 3.2, carPaint);
    canvas.drawCircle(Offset(w * 0.75, h * 0.66), 3.2, carPaint);

    // 5. Center Grille
    canvas.drawLine(Offset(w * 0.40, h * 0.68), Offset(w * 0.60, h * 0.68), carPaint);

    // 6. Tires
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.16, h * 0.80, w * 0.12, h * 0.14), const Radius.circular(3)),
      fillPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.72, h * 0.80, w * 0.12, h * 0.14), const Radius.circular(3)),
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =============================================================================
// VECTOR ILLUSTRATION 3: ISOMETRIC PARCEL BOX WITH GOLD SPARKLES
// =============================================================================
class ParcelBoxIllustrationPainter extends CustomPainter {
  const ParcelBoxIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final boxPaint = Paint()
      ..color = AppColors.deepForestGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final goldSparklePaint = Paint()
      ..color = const Color(0xFFEAD188)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    // 1. Sparkle rays above box
    canvas.drawLine(Offset(w * 0.76, h * 0.08), Offset(w * 0.76, h * 0.20), goldSparklePaint);
    canvas.drawLine(Offset(w * 0.86, h * 0.14), Offset(w * 0.80, h * 0.24), goldSparklePaint);
    canvas.drawLine(Offset(w * 0.66, h * 0.14), Offset(w * 0.72, h * 0.24), goldSparklePaint);

    // 2. Isometric Top Diamond Face
    final topFace = Path();
    topFace.moveTo(w * 0.48, h * 0.32);
    topFace.lineTo(w * 0.82, h * 0.48);
    topFace.lineTo(w * 0.48, h * 0.64);
    topFace.lineTo(w * 0.14, h * 0.48);
    topFace.close();
    canvas.drawPath(topFace, boxPaint);

    // 3. Left Face
    final leftFace = Path();
    leftFace.moveTo(w * 0.14, h * 0.48);
    leftFace.lineTo(w * 0.48, h * 0.64);
    leftFace.lineTo(w * 0.48, h * 0.94);
    leftFace.lineTo(w * 0.14, h * 0.78);
    leftFace.close();
    canvas.drawPath(leftFace, boxPaint);

    // 4. Right Face
    final rightFace = Path();
    rightFace.moveTo(w * 0.48, h * 0.64);
    rightFace.lineTo(w * 0.82, h * 0.48);
    rightFace.lineTo(w * 0.82, h * 0.78);
    rightFace.lineTo(w * 0.48, h * 0.94);
    rightFace.close();
    canvas.drawPath(rightFace, boxPaint);

    // 5. Tape crease across top
    canvas.drawLine(Offset(w * 0.31, h * 0.40), Offset(w * 0.65, h * 0.56), boxPaint..strokeWidth = 1.3);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
