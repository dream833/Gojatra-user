import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/services/location_service.dart';

/// Modal bottom sheet shown whenever device location (GPS) is turned OFF.
/// Adheres strictly to 100% GetView pattern (< 500 lines).
class LocationDisabledSheet extends GetView<LocationService> {
  const LocationDisabledSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(22.w, 14.h, 22.w, 24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 24.r,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 44.w,
            height: 4.5.h,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),

          SizedBox(height: 20.h),

          // Pulsing Location-Off Icon
          Container(
            width: 72.r,
            height: 72.r,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7), // Warm amber tint
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFF59E0B).withOpacity(0.3),
                width: 2.0,
              ),
            ),
            child: Center(
              child: Icon(
                Iconsax.location_slash5,
                color: const Color(0xFFD97706),
                size: 34.sp,
              ),
            ),
          ),

          SizedBox(height: 18.h),

          // Title
          Text(
            'Device location is turned off',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 19.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.nearBlack,
              letterSpacing: -0.3,
            ),
          ),

          SizedBox(height: 8.h),

          // Subtitle
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Text(
              'Go Jatra needs your device location to detect your pickup spot automatically and show nearby captains on the map.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.softSlate,
                height: 1.42,
              ),
            ),
          ),

          SizedBox(height: 18.h),

          // Helpful hint box
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: AppColors.stone,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.warmBeige, width: 1.0),
            ),
            child: Row(
              children: [
                Icon(
                  Iconsax.info_circle,
                  color: AppColors.deepForestGreen,
                  size: 18.sp,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    'Swipe down from top of phone to turn on Location (GPS), or tap button below.',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.nearBlack,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 22.h),

          // Primary CTA: Turn on Location
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: ElevatedButton(
              onPressed: () {
                Get.back();
                controller.openDeviceLocationSettings();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForestGreen,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on_rounded, color: Colors.white, size: 20.sp),
                  SizedBox(width: 8.w),
                  Text(
                    'Turn on Location',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 10.h),

          // Secondary CTA: Enter Pickup Manually
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: TextButton(
              onPressed: () => Get.back(),
              child: Text(
                'Enter Pickup Manually',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.softSlate,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
