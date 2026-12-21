import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/functions/app_config.dart' as fn_cfg;
import '../routes/app_pages.dart';

/// Ultra-Premium Modal Confirmation Dialog for GO JATRA:
/// Replaces generic unstyled alert dialogs with a high-end card design:
/// - Distinctive circular icon badge with soft colored tint
/// - Refined Manrope typography with clear hierarchy
/// - Two balanced action buttons (Cancel in soft stone, Confirm in brand color)
class AppConfirmationDialog extends GetView {
  final IconData icon;
  final Color iconColor;
  final Color badgeBgColor;
  final String title;
  final String message;
  final String confirmText;
  final Color confirmColor;
  final VoidCallback onConfirm;
  final String cancelText;

  const AppConfirmationDialog({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.badgeBgColor,
    required this.title,
    required this.message,
    required this.confirmText,
    required this.confirmColor,
    required this.onConfirm,
    this.cancelText = 'Cancel',
  });

  /// Show Logout Confirmation Dialog
  static void showLogoutDialog(BuildContext context) {
    Get.dialog(
      AppConfirmationDialog(
        icon: Iconsax.logout_1,
        iconColor: const Color(0xFFD32F2F),
        badgeBgColor: const Color(0xFFFDE8E8),
        title: 'Log out of GO JATRA?',
        message:
            'Are you sure you want to log out? You will need to verify your phone number to sign back in.',
        confirmText: 'Log out',
        confirmColor: const Color(0xFFD32F2F),
        onConfirm: () async {
          await fn_cfg.getBox.remove(fn_cfg.USER_TOKEN);
          await fn_cfg.getBox.remove(fn_cfg.USER_DATA);
          Get.back();
          Get.offAllNamed(Routes.LOGIN);
        },
      ),
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.55),
      transitionDuration: const Duration(milliseconds: 220),
    );
  }

  /// Show App Exit Confirmation Dialog
  static void showExitDialog(BuildContext context) {
    Get.dialog(
      AppConfirmationDialog(
        icon: Iconsax.car,
        iconColor: AppColors.deepForestGreen,
        badgeBgColor: AppColors.stone,
        title: 'Exit GO JATRA?',
        message:
            'Are you sure you want to exit the app? Your active ride preferences will be saved.',
        confirmText: 'Exit App',
        confirmColor: AppColors.deepForestGreen,
        onConfirm: () {
          Get.back();
          SystemNavigator.pop();
        },
      ),
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.55),
      transitionDuration: const Duration(milliseconds: 220),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 24.h),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: AppColors.warmBeige.withOpacity(0.8),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.14),
              blurRadius: 28.r,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. Circular Icon Badge
            Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                color: badgeBgColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(icon, size: 26.sp, color: iconColor),
              ),
            ),

            SizedBox(height: 16.h),

            // 2. Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
                letterSpacing: -0.3,
              ),
            ),

            SizedBox(height: 8.h),

            // 3. Message
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.softSlate,
                height: 1.45,
              ),
            ),

            SizedBox(height: 24.h),

            // 4. Action Buttons (Cancel + Confirm)
            Row(
              children: [
                // Cancel Button
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.stone,
                      elevation: 0,
                      minimumSize: Size(double.infinity, 48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                        side: BorderSide(
                          color: AppColors.warmBeige.withOpacity(0.9),
                        ),
                      ),
                    ),
                    child: Text(
                      cancelText,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.nearBlack,
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 12.w),

                // Confirm Action Button
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      onConfirm();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: confirmColor,
                      elevation: 0,
                      minimumSize: Size(double.infinity, 48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      shadowColor: confirmColor.withOpacity(0.35),
                    ),
                    child: Text(
                      confirmText,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
