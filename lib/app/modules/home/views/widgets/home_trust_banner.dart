import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/home_controller.dart';

class HomeTrustBanner extends GetView<HomeController> {
  const HomeTrustBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.showSafetySheet(),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        height: 74.h,
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        decoration: BoxDecoration(
          color: const Color(0xFFE8ECDD), // Spec pale sage
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: AppColors.warmBeige.withOpacity(0.9),
            width: 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Shield-check icon on left (#075B30)
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: AppColors.stone,
                borderRadius: BorderRadius.circular(11.r),
              ),
              child: Center(
                child: Icon(
                  Iconsax.shield_tick,
                  color: AppColors.deepForestGreen,
                  size: 20.sp,
                ),
              ),
            ),

            SizedBox(width: 12.w),

            // Heading & Subtext
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Heading: refined Manrope 700, 14 sp
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Reliable rides, clear fares.',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.nearBlack,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  // Subtext: Manrope 500, 11.5 sp
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Verified captains · Upfront pricing',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.softSlate,
                      ),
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
