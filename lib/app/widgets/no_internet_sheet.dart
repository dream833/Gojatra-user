import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../data/services/connectivity_service.dart';

/// Premium No-Internet Sheet with animated Lottie illustration
/// strictly extends `GetView<ConnectivityService>`
class NoInternetSheet extends GetView<ConnectivityService> {
  const NoInternetSheet({super.key});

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

            // Offline Status Pill
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFDE8E8),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: const Color(0xFFF5B7B1),
                  width: 1.0,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Iconsax.wifi_square,
                      size: 15.sp,
                      color: const Color(0xFFC0392B),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      'NETWORK OFFLINE',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: const Color(0xFFC0392B),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 14.h),

            // Lottie Offline Animation
            SizedBox(
              width: 170.w,
              height: 140.h,
              child: Lottie.asset(
                'assets/lottie/no_internet.json',
                fit: BoxFit.contain,
                repeat: !isTest,
                animate: !isTest,
              ),
            ),

            SizedBox(height: 12.h),

            // Title
            Text(
              'No Internet Connection',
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
              'We cannot reach Go Jatra servers right now. Please verify your Wi-Fi or mobile data settings and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: AppColors.softSlate,
              ),
            ),

            SizedBox(height: 24.h),

            // Retry Connection Button
            Obx(() {
              final isChecking = controller.isChecking.value;
              return SizedBox(
                width: double.infinity,
                height: 52.h,
                child: ElevatedButton(
                  onPressed: isChecking
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          controller.retryConnection();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForestGreen,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  child: isChecking
                      ? SizedBox(
                          width: 22.w,
                          height: 22.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Iconsax.refresh,
                                size: 19.sp,
                                color: Colors.white,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'Retry Connection',
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              );
            }),

            SizedBox(height: 10.h),

            // Dismiss text button
            TextButton(
              onPressed: () {
                controller.dismissNoInternetPrompt();
              },
              child: Text(
                'Dismiss for now',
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
}
