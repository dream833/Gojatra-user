import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/routes/app_pages.dart';
import '../../controllers/home_controller.dart';

/// Greeting & Pickup Location Header: "Good evening, Arjun" + "Salt Lake, Kolkata"
class HomeGreetingHeader extends GetView<HomeController> {
  const HomeGreetingHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Greeting: "Good evening, Arjun" - refined premium typography
        Obx(() {
          return Text(
            controller.greetingText,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 21.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.nearBlack,
              letterSpacing: -0.3,
              height: 1.2,
            ),
          );
        }),

        SizedBox(height: 4.h),

        // Pickup Location Pill: "● Salt Lake, Kolkata >" - navigates to dedicated Pickup Location view
        GestureDetector(
          onTap: () => Get.toNamed(Routes.PICKUP_LOCATION),
          behavior: HitTestBehavior.opaque,
          child: Container(
            constraints: BoxConstraints(minHeight: 38.h), // Touch target >= 48 dp with hit test
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Green location dot (#159447)
                Container(
                  width: 7.5.w,
                  height: 7.5.w,
                  decoration: const BoxDecoration(
                    color: AppColors.freshGreen,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 7.w),
                // Pickup text
                Flexible(
                  child: Obx(() {
                    return Text(
                      controller.pickupLocation.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.softSlate,
                      ),
                    );
                  }),
                ),
                SizedBox(width: 3.w),
                // Chevron icon
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16.sp,
                  color: AppColors.softSlate,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
