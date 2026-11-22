import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/services/location_service.dart';

/// Interactive warning banner displayed when device GPS/Location service is OFF.
/// 100% GetView pattern (< 500 lines).
class LocationStatusBanner extends GetView<LocationService> {
  const LocationStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final locationService = Get.isRegistered<LocationService>()
        ? Get.find<LocationService>()
        : Get.put(LocationService());

    return Obx(() {
      if (locationService.isLocationServiceEnabled.value) {
        return const SizedBox.shrink();
      }

      return Padding(
        padding: EdgeInsets.only(bottom: 10.h),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => locationService.promptEnableLocation(),
            borderRadius: BorderRadius.circular(14.r),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB), // Amber soft tint
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withOpacity(0.4),
                  width: 1.0,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withOpacity(0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Iconsax.location_slash5,
                      color: const Color(0xFFD97706),
                      size: 16.sp,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Device location is turned off',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF92400E),
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          'Tap to turn on GPS for accurate pickup',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: AppColors.deepForestGreen,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      'Turn ON',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
