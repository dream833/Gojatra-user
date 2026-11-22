import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../controllers/bottom_nav_controller.dart';

/// Floating white rounded navigation bar adhering to GO JATRA specification:
/// - Left/right margin: 16 dp
/// - Bottom margin above gesture area: 10 dp
/// - Height: 66 dp, Radius: 28 dp
/// - Soft White card (#FFFEFB) with subtle warm border & soft shadow
/// - Selected item: Deep Forest Green (#075B30) pill with white icon & label
/// - Inactive items: Soft Slate (#656B66) icon and label
/// - Background barrier: Warm Ivory (#F8F6F0) to prevent content peaking
class BottomNavView extends GetView<BottomNavController> {
  const BottomNavView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!controller.isVisible.value) {
        return const SizedBox.shrink();
      }

      final current = controller.currentIndex.value;

      return Container(
        color: AppColors.background, // Warm ivory #F8F6F0 opaque background shield
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 10.h),
            child: Container(
              height: 66.h,
              decoration: BoxDecoration(
                color: AppColors.softWhite,
                borderRadius: BorderRadius.circular(28.r),
                border: Border.all(
                  color: AppColors.warmBeige.withOpacity(0.85),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 18.r,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: current == 0 ? 4 : 3,
                    child: _buildNavItem(
                      index: 0,
                      label: 'Home',
                      icon: Iconsax.home_2,
                      isSelected: current == 0,
                    ),
                  ),
                  Expanded(
                    flex: current == 1 ? 4 : 3,
                    child: _buildNavItem(
                      index: 1,
                      label: 'Activity',
                      icon: Iconsax.clipboard_text,
                      isSelected: current == 1,
                      badgeCount: controller.activeRidesCount.value,
                    ),
                  ),
                  Expanded(
                    flex: current == 2 ? 4 : 3,
                    child: _buildNavItem(
                      index: 2,
                      label: 'Offers',
                      icon: Iconsax.percentage_square,
                      isSelected: current == 2,
                      hasDot: controller.hasNewOffers.value,
                    ),
                  ),
                  Expanded(
                    flex: current == 3 ? 4 : 3,
                    child: _buildNavItem(
                      index: 3,
                      label: 'Profile',
                      icon: Iconsax.user,
                      isSelected: current == 3,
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

  Widget _buildNavItem({
    required int index,
    required String label,
    required IconData icon,
    required bool isSelected,
    int badgeCount = 0,
    bool hasDot = false,
  }) {
    if (isSelected) {
      // Selected State: Deep Forest Green (#075B30) Pill with White Icon & Text
      return GestureDetector(
        onTap: () => controller.changeTab(index),
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: Container(
            height: 42.h,
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            decoration: BoxDecoration(
              color: AppColors.deepForestGreen,
              borderRadius: BorderRadius.circular(21.r),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 18.sp,
                      color: Colors.white,
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Inactive State: Soft Slate (#656B66) Icon and Label, minimum touch target >= 48 dp
    return GestureDetector(
      onTap: () => controller.changeTab(index),
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: Container(
          height: 48.h, // Minimum touch target >= 48 dp
          alignment: Alignment.center,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 20.sp,
                    color: AppColors.softSlate,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.softSlate,
                    ),
                  ),
                ],
              ),
              // Unread Dot: Champagne Gold (#C9A55A)
              if (hasDot)
                Positioned(
                  top: -1.h,
                  right: -4.w,
                  child: Container(
                    width: 6.5.w,
                    height: 6.5.w,
                    decoration: const BoxDecoration(
                      color: AppColors.champagneGold,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              // Count Badge
              if (badgeCount > 0)
                Positioned(
                  top: -2.h,
                  right: -7.w,
                  child: Container(
                    padding: EdgeInsets.all(3.r),
                    decoration: const BoxDecoration(
                      color: AppColors.deepForestGreen,
                      shape: BoxShape.circle,
                    ),
                    constraints: BoxConstraints(minWidth: 14.w, minHeight: 14.w),
                    child: Center(
                      child: Text(
                        '$badgeCount',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 8.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
