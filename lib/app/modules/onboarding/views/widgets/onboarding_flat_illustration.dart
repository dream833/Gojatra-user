import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/config/appimages.dart';
import '../../controllers/onboarding_controller.dart';

class OnboardingFlatIllustration extends GetView<OnboardingController> {
  final String illustrationId;

  const OnboardingFlatIllustration({
    super.key,
    required this.illustrationId,
  });

  String _getImagePath(String id) {
    switch (id) {
      case 'bike':
        return AppImages.onboardingBike;
      case 'comfort':
        return AppImages.onboardingComfort;
      case 'fare':
      default:
        return AppImages.onboardingFare;
    }
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = _getImagePath(illustrationId);

    // Direct background attachment: zero artificial white circular boxes,
    // zero stacked background rings, 100% transparent PNG resting cleanly
    // and directly on the warm ivory page canvas.
    return Container(
      width: double.infinity,
      height: 250.h,
      alignment: Alignment.center,
      child: Image.asset(
        imagePath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _buildVectorFallback(illustrationId),
      ),
    );
  }

  Widget _buildVectorFallback(String id) {
    switch (id) {
      case 'bike':
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Iconsax.routing,
              size: 58.sp,
              color: AppColors.primary,
            ),
            SizedBox(height: 8.h),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24.w,
                  height: 3.5.h,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(width: 4.w),
                Container(
                  width: 6.w,
                  height: 3.5.h,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ],
            ),
          ],
        );
      case 'comfort':
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Iconsax.car,
              size: 62.sp,
              color: AppColors.primary,
            ),
            SizedBox(height: 8.h),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Iconsax.shield_tick,
                  size: 16.sp,
                  color: AppColors.primary,
                ),
                SizedBox(width: 6.w),
                Text(
                  'Clean & Verified Cabs',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        );
      case 'fare':
      default:
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Iconsax.wallet_3,
              size: 58.sp,
              color: AppColors.primary,
            ),
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                'Fixed Fare Guarantee',
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        );
    }
  }
}
