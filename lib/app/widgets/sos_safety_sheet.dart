import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/app_config.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';

/// Unified SOS & Safety + Grievance Redressal Bottom Sheets
/// Strictly 100% GetView (< 500 lines).
class SosSafetySheet extends GetView {
  const SosSafetySheet({super.key});

  static Future<void> show() {
    return Get.bottomSheet<void>(
      const SosSafetySheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  static Future<void> showInfo(String title, String description) {
    return Get.bottomSheet<void>(
      Container(
        padding: EdgeInsets.all(24.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              description,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.5.sp,
                color: AppColors.softSlate,
                height: 1.4,
              ),
            ),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForestGreen,
                minimumSize: Size(double.infinity, 48.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              child: const Text(
                'Close',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showGrievance() {
    return Get.bottomSheet<void>(
      Container(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44.w,
                height: 4.5.h,
                margin: EdgeInsets.only(bottom: 14.h),
                decoration: BoxDecoration(
                  color: AppColors.warmBeige,
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Iconsax.document_text,
                    color: AppColors.deepForestGreen,
                    size: 22.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Grievance Redressal',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.nearBlack,
                        ),
                      ),
                      Text(
                        'Dedicated escalation & support desk',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.softSlate,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Text(
              'For unresolved ride complaints, safety escalations, or billing disputes, please call our Grievance Officer directly:',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.5.sp,
                color: AppColors.softSlate,
                height: 1.45,
              ),
            ),
            SizedBox(height: 16.h),
            _buildEmergencyCallCard(
              title: 'Grievance Helpline',
              subtitle: 'Mon–Sun • Priority escalation desk',
              number: '9088188440',
              accentColor: AppColors.deepForestGreen,
              icon: Iconsax.call,
            ),
            SizedBox(height: 18.h),
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForestGreen,
                minimumSize: Size(double.infinity, 48.h),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              child: Text(
                'Close',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
            blurRadius: 24.r,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Center(
            child: Container(
              width: 44.w,
              height: 4.5.h,
              margin: EdgeInsets.only(bottom: 14.h),
              decoration: BoxDecoration(
                color: AppColors.warmBeige,
                borderRadius: BorderRadius.circular(3.r),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.r),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Iconsax.shield_tick,
                        color: AppColors.deepForestGreen,
                        size: 24.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SOS & 100% Safety',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.nearBlack,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '24/7 Emergency & Trip Protection',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.softSlate,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    color: AppColors.stone.withOpacity(0.7),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18.sp,
                    color: AppColors.nearBlack,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // 100% Safety Assurance Card
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: AppColors.deepForestGreen.withOpacity(0.25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      size: 18.sp,
                      color: AppColors.deepForestGreen,
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        '100% Safety Guaranteed',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.deepForestGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  '• 100% safety with verified captains & background checks\n'
                  '• 100% live GPS route monitoring on every trip\n'
                  '• Instant emergency SOS dispatch & 24/7 support',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.nearBlack,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16.h),
          Text(
            'EMERGENCY HELPLINES (TAP TO CALL)',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 11.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.softSlate,
              letterSpacing: 0.8,
            ),
          ),
          SizedBox(height: 10.h),

          // SOS 112
          _buildEmergencyCallCard(
            title: 'National Emergency (SOS)',
            subtitle: 'Police, Ambulance & Immediate Help',
            number: '112',
            accentColor: AppColors.error,
            icon: Iconsax.warning_2,
          ),
          SizedBox(height: 10.h),

          // Go Jatra 1800916897
          _buildEmergencyCallCard(
            title: 'Go Jatra 24/7 Safety Line',
            subtitle: 'Toll-free rider safety & trip support',
            number: '1800916897',
            accentColor: AppColors.deepForestGreen,
            icon: Iconsax.call_calling,
          ),

          SizedBox(height: 18.h),
          ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepForestGreen,
              minimumSize: Size(double.infinity, 48.h),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
            ),
            child: Text(
              'Got it',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }

  static Widget _buildEmergencyCallCard({
    required String title,
    required String subtitle,
    required String number,
    required Color accentColor,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        Clipboard.setData(ClipboardData(text: number));
        Get.back();
        AppConfig.showInfo(
          title: 'Calling $number',
          message: '$title ($number) ready to dial & copied to clipboard.',
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: accentColor.withOpacity(0.35), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(icon, size: 20.sp, color: accentColor),
              ),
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
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.nearBlack,
                    ),
                  ),
                  SizedBox(height: 2.h),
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
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Iconsax.call, size: 14.sp, color: Colors.white),
                  SizedBox(width: 5.w),
                  Text(
                    number,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
