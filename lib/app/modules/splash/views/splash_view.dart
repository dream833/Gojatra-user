import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/app_typography.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/config/appimages.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // warm ivory #F7F5EF
      body: Stack(
        children: [
          // Subtle Ambient Topographical Contours at the top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 320.h,
            child: CustomPaint(
              painter: _SplashContourPainter(),
            ),
          ),

          // Vertically Centered Content: Logo, Headline, Descriptor
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Circular White Logo Container
                AnimatedBuilder(
                  animation: controller.animationController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: controller.logoScaleAnimation.value,
                      child: Opacity(
                        opacity: controller.logoFadeAnimation.value,
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    width: 126.w,
                    height: 126.w,
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.08),
                          blurRadius: 30.r,
                          spreadRadius: 4.r,
                          offset: const Offset(0, 10),
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 12.r,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        AppImages.logoBadge,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Center(
                          child: Icon(
                            Iconsax.routing,
                            size: 48.sp,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                // Headline & Descriptor
                SlideTransition(
                  position: controller.contentSlideAnimation,
                  child: FadeTransition(
                    opacity: controller.contentFadeAnimation,
                    child: Column(
                      children: [
                        // "GO JATRA": ExtraBold, 44–48 px
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'GO ',
                              style: AppTypography.splashTitle(
                                color: AppColors.textPrimary, // Charcoal #202522
                              ),
                            ),
                            Text(
                              'JATRA',
                              style: AppTypography.splashTitle(
                                color: AppColors.primary, // Deep Forest #075B30
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 8.h),

                        // Descriptor: Medium, 17–18 px
                        Text(
                          'Rides  •  Deliveries  •  Everyday',
                          style: AppTypography.splashDescriptor(
                            color: AppColors.textPrimary.withOpacity(0.85), // Charcoal
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Single Small Loader & Caption
          Positioned(
            bottom: 48.h,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: controller.contentFadeAnimation,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // One small loader near the bottom
                  SizedBox(
                    width: 28.w,
                    height: 28.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5.w,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary, // Deep Forest Green #075B30
                      ),
                      backgroundColor: AppColors.primary.withOpacity(0.12),
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // Loading caption: Medium, 16 px
                  Text(
                    'Moving your city, beautifully.',
                    style: AppTypography.splashLoadingCaption(
                      color: AppColors.primary, // Deep Forest Green #075B30
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Delicate ambient contour lines at the top of the warm ivory splash screen
class _SplashContourPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = const Color(0xFFE5DFD4).withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 0; i < 4; i++) {
      final path = Path();
      final double offset = i * 42.0;
      path.moveTo(0, h * 0.15 + offset);
      path.cubicTo(
        w * 0.3,
        h * 0.05 + offset,
        w * 0.7,
        h * 0.35 + offset,
        w,
        h * 0.12 + offset,
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
