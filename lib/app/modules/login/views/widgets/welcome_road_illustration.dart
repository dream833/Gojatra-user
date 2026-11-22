import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/login_controller.dart';

/// Flat vector route-and-location-pin illustration adhering to exact specifications:
/// - Box: 176 × 176 dp
/// - Position: centered horizontally
/// - Subject: a green location pin above a curved road
/// - Road line: one dark-green curve (#075B30) with one small gold accent (#C9A55A)
/// - Background route lines: maximum two, 1 dp, low-opacity beige (#E7E0D3)
/// - No gradients, no 3D shadows, no vehicle image, no large map image
class WelcomeRoadIllustration extends GetView<LoginController> {
  const WelcomeRoadIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 176.w,
        height: 176.h,
        child: CustomPaint(
          size: Size(176.w, 176.h),
          painter: _FlatRoutePinPainter(),
        ),
      ),
    );
  }
}

class _FlatRoutePinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Background route lines: maximum two, 1 dp, low-opacity beige (#E7E0D3)
    final bgLinePaint = Paint()
      ..color = const Color(0xFFE7E0D3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Line 1
    final bgPath1 = Path();
    bgPath1.moveTo(w * 0.05, h * 0.38);
    bgPath1.cubicTo(
      w * 0.30,
      h * 0.18,
      w * 0.70,
      h * 0.50,
      w * 0.95,
      h * 0.28,
    );
    canvas.drawPath(bgPath1, bgLinePaint);

    // Line 2
    final bgPath2 = Path();
    bgPath2.moveTo(w * 0.10, h * 0.75);
    bgPath2.cubicTo(
      w * 0.40,
      h * 0.60,
      w * 0.65,
      h * 0.85,
      w * 0.90,
      h * 0.70,
    );
    canvas.drawPath(bgPath2, bgLinePaint);

    // Small waypoint loop indicator on background route (beige)
    canvas.drawCircle(Offset(w * 0.78, h * 0.33), 3.5.r, bgLinePaint);

    // 2. Road line: one dark-green curve (#075B30)
    final roadPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round;

    final roadPath = Path();
    roadPath.moveTo(w * 0.25, h * 0.88);
    roadPath.cubicTo(
      w * 0.42,
      h * 0.82,
      w * 0.38,
      h * 0.58,
      w * 0.50,
      h * 0.46,
    );

    // Continue road leading directly beneath the location pin
    roadPath.cubicTo(
      w * 0.56,
      h * 0.40,
      w * 0.56,
      h * 0.36,
      w * 0.52,
      h * 0.32,
    );
    canvas.drawPath(roadPath, roadPaint);

    // Small Gold Route Accent (#C9A55A) along the path
    final goldAccentPaint = Paint()
      ..color = const Color(0xFFC9A55A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round;

    final goldSegment = Path();
    goldSegment.moveTo(w * 0.25, h * 0.88);
    goldSegment.cubicTo(
      w * 0.31,
      h * 0.86,
      w * 0.35,
      h * 0.80,
      w * 0.38,
      h * 0.72,
    );
    canvas.drawPath(goldSegment, goldAccentPaint);

    // 3. Green Location Pin above the curved road (Subject: #075B30)
    final pinCenter = Offset(w * 0.52, h * 0.22);
    final pinRadius = 14.r;

    final pinPath = Path();
    pinPath.moveTo(pinCenter.dx, pinCenter.dy + 15.r);
    pinPath.cubicTo(
      pinCenter.dx - pinRadius,
      pinCenter.dy + 4.r,
      pinCenter.dx - pinRadius,
      pinCenter.dy - pinRadius,
      pinCenter.dx,
      pinCenter.dy - pinRadius,
    );
    pinPath.cubicTo(
      pinCenter.dx + pinRadius,
      pinCenter.dy - pinRadius,
      pinCenter.dx + pinRadius,
      pinCenter.dy + 4.r,
      pinCenter.dx,
      pinCenter.dy + 15.r,
    );
    pinPath.close();

    final pinPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;
    canvas.drawPath(pinPath, pinPaint);

    // Pin interior dot (Warm ivory #F8F6F0)
    final innerDot = Paint()
      ..color = AppColors.background
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(pinCenter.dx, pinCenter.dy - 2.5.r), 5.r, innerDot);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
