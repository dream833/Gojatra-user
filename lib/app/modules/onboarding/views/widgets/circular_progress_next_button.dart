import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/onboarding_controller.dart';

class CircularProgressNextButton extends GetView<OnboardingController> {
  final double progress;
  final bool isLastPage;
  final VoidCallback onTap;
  final Color activeColor;

  const CircularProgressNextButton({
    super.key,
    required this.progress,
    required this.isLastPage,
    required this.onTap,
    this.activeColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final double buttonSize = 74.w;
    final double innerButtonSize = 56.w;
    final double strokeWidth = 3.5.w;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: progress, end: progress),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
      builder: (context, animatedValue, child) {
        return SizedBox(
          width: buttonSize,
          height: buttonSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Circular Arc Progress Painter
              CustomPaint(
                size: Size(buttonSize, buttonSize),
                painter: _CircularProgressPainter(
                  progress: animatedValue,
                  strokeWidth: strokeWidth,
                  trackColor: AppColors.borderLight,
                  progressColor: activeColor,
                ),
              ),

              // Inner Action Button
              GestureDetector(
                onTap: onTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: innerButtonSize,
                  height: innerButtonSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: isLastPage
                          ? [AppColors.accent, AppColors.accentOrange]
                          : [activeColor, activeColor.withOpacity(0.85)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isLastPage ? AppColors.accent : activeColor)
                            .withOpacity(0.35),
                        blurRadius: 14.r,
                        spreadRadius: 2.r,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, anim) =>
                          ScaleTransition(scale: anim, child: child),
                      child: Icon(
                        isLastPage
                            ? Iconsax.arrow_right_3
                            : Iconsax.arrow_right_3,
                        key: ValueKey<bool>(isLastPage),
                        color: Colors.white,
                        size: 22.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color progressColor;

  _CircularProgressPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Track Paint
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    // Progress Paint
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    // Start from top (-pi / 2)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.trackColor != trackColor;
  }
}
