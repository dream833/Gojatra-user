import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../data/config/appcolor.dart';
import '../../controllers/login_controller.dart';

/// System-style OTP Loading Modal adhering to exact design system specifications:
/// Implemented strictly as `GetView<LoginController>` (zero StatefulWidget).
/// - Dark overlay at 55–60% opacity
/// - Modal width: screen width minus 48 px
/// - Modal padding: 32 px
/// - Modal radius: 24 px
/// - Soft shadow only; no border
/// - Spinner: 46 px circular partial ring in green
/// - Spinner to title: 24 px
/// - Title to description: 12 px
/// - 1.2s smooth rotation with soft modal fade-in
class OtpLoadingModal extends GetView<LoginController> {
  const OtpLoadingModal({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Stack(
      children: [
        // 1. Dark overlay at about 55–60% opacity
        Positioned.fill(
          child: Container(
            color: Colors.black.withOpacity(0.58),
          ),
        ),

        // 2. Centered System-style Modal
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            builder: (context, opacity, child) {
              return Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: 0.94 + (0.06 * opacity),
                  child: child,
                ),
              );
            },
            child: Container(
              // Modal width: screen width minus 48 px (24 px padding on each side)
              width: screenWidth - 48.w,
              padding: EdgeInsets.all(32.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
                // Soft shadow only; no border
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 32.r,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 46 px circular partial ring in green driven by controller's 1.2s rotation
                  RotationTransition(
                    turns: controller.spinnerRotationController,
                    child: SizedBox(
                      width: 46.w,
                      height: 46.w,
                      child: CustomPaint(
                        painter: _PartialRingPainter(),
                      ),
                    ),
                  ),

                  // Spinner to title: 24 px
                  SizedBox(height: 24.h),

                  // Title: "Sending your code" -> "Still working—thanks for waiting."
                  Obx(() {
                    return Text(
                      controller.loadingTitle.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 24 / 18,
                      ),
                    );
                  }),

                  // Title to description: 12 px
                  SizedBox(height: 12.h),

                  // Description: "This will only take a moment."
                  Obx(() {
                    return Text(
                      controller.loadingSubtitle.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                        height: 20 / 14,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PartialRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 5.0) / 2;

    // Faint subtle background track
    final bgPaint = Paint()
      ..color = AppColors.primary.withOpacity(0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;
    canvas.drawCircle(center, radius, bgPaint);

    // Deep Forest Green Partial Ring
    final arcPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    // Circular partial ring (~275 degrees)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 1.52,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
