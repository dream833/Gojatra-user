import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/home_controller.dart';

/// Go Parcel "Coming Soon" Modal Sheet
/// Presents an animated Lottie illustration of a delivery parcel box,
/// informative value propositions, and an interactive "Notify Me" priority button.
class ParcelComingSoonSheet extends GetView<HomeController> {
  const ParcelComingSoonSheet({super.key});

  static void show() {
    HapticFeedback.mediumImpact();
    Get.bottomSheet(
      const ParcelComingSoonSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');

    return Container(
      constraints: BoxConstraints(maxHeight: 0.88.sh),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 24.r,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 28.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 44.w,
              height: 4.5.h,
              decoration: BoxDecoration(
                color: AppColors.warmBeige,
                borderRadius: BorderRadius.circular(3.r),
              ),
            ),

            SizedBox(height: 16.h),

            // Badge pill
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: const Color(0xFFEAD188).withOpacity(0.35),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: const Color(0xFFC9A23E),
                  width: 1.0,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Iconsax.box_tick,
                      size: 15.sp,
                      color: const Color(0xFF7B5226),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      'GO PARCEL • COMING SOON',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: const Color(0xFF7B5226),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 14.h),

            // Lottie Animation
            SizedBox(
              width: 170.w,
              height: 140.h,
              child: Lottie.asset(
                'assets/lottie/parcel_coming_soon.json',
                fit: BoxFit.contain,
                repeat: !isTest,
                animate: !isTest,
              ),
            ),

            SizedBox(height: 12.h),

            // Heading
            Text(
              'Express Delivery in Kolkata',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 22.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
                letterSpacing: -0.4,
              ),
            ),

            SizedBox(height: 8.h),

            // Description
            Text(
              'We are fine-tuning our city courier service! Send documents, packages, groceries, and gifts across town with live rider tracking.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: AppColors.softSlate,
              ),
            ),

            SizedBox(height: 18.h),

            // Value propositions list
            _buildFeatureTile(
              icon: Iconsax.flash_1,
              title: 'Doorstep Pickup in < 15 mins',
              subtitle: 'Nearest captain assigned automatically for instant pickup',
            ),
            SizedBox(height: 10.h),
            _buildFeatureTile(
              icon: Iconsax.routing,
              title: 'Live Real-Time Map Tracking',
              subtitle: 'Share route link with sender and recipient effortlessly',
            ),
            SizedBox(height: 10.h),
            _buildFeatureTile(
              icon: Iconsax.shield_security,
              title: 'Secure OTP Handover',
              subtitle: 'Guaranteed delivery verified by recipient pin code',
            ),

            SizedBox(height: 20.h),

            // Notify Me / Priority Waitlist Button
            Obx(() {
              final isNotified = controller.isParcelNotified.value;
              return SizedBox(
                width: double.infinity,
                height: 52.h,
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    controller.toggleParcelWaitlist();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    backgroundColor: isNotified
                        ? const Color(0xFF075B30).withOpacity(0.12)
                        : AppColors.deepForestGreen,
                    elevation: isNotified ? 0 : 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      side: isNotified
                          ? const BorderSide(color: AppColors.deepForestGreen, width: 1.5)
                          : BorderSide.none,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isNotified ? Iconsax.tick_circle : Iconsax.notification_bing,
                          size: 18.sp,
                          color: isNotified ? AppColors.deepForestGreen : Colors.white,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          isNotified ? "You're on the Priority List! ✓" : 'Notify Me When Available',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: isNotified ? AppColors.deepForestGreen : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            SizedBox(height: 10.h),

            // Dismiss / Back
            TextButton(
              onPressed: () => Get.back(),
              child: Text(
                'Back to rides',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.softSlate,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.stone.withOpacity(0.6),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.warmBeige.withOpacity(0.5),
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(7.r),
            decoration: BoxDecoration(
              color: AppColors.deepForestGreen.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.deepForestGreen, size: 16.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nearBlack,
                  ),
                ),
                SizedBox(height: 1.5.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.softSlate,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
