import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../data/services/connectivity_service.dart';

/// Floating offline status banner
/// Appears when internet is lost and allows user to tap to re-open
/// the full No Internet Lottie prompt.
class NoInternetBanner extends GetView<ConnectivityService> {
  const NoInternetBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ConnectivityService>()) {
      return const SizedBox.shrink();
    }

    return Obx(() {
      if (controller.isOnline.value) {
        return const SizedBox.shrink();
      }

      return GestureDetector(
        onTap: () => controller.showNoInternetPrompt(),
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: double.infinity,
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2320),
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 8.r,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                Iconsax.wifi_square,
                color: const Color(0xFFE57373),
                size: 16.sp,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  'No internet connection. Tap to reconnect.',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.92),
                  ),
                ),
              ),
              Text(
                'Retry',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF00D563),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
