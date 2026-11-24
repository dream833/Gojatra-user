import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/plan_ride_controller.dart';

class PlanRideDualRouteCard extends GetView<PlanRideController> {
  const PlanRideDualRouteCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isPickupActive = controller.isEditingPickup.value;

      return Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: AppColors.warmBeige.withOpacity(0.9),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 14.r,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left route markers (● dot, vertical dotted path, ■ square)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: const BoxDecoration(
                    color: Color(0xFF159447),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(height: 3.h),
                Container(width: 2.w, height: 4.h, color: AppColors.warmBeige),
                SizedBox(height: 3.h),
                Container(width: 2.w, height: 4.h, color: AppColors.warmBeige),
                SizedBox(height: 3.h),
                Container(width: 2.w, height: 4.h, color: AppColors.warmBeige),
                SizedBox(height: 3.h),
                Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: BoxDecoration(
                    color: AppColors.deepForestGreen,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ],
            ),

            SizedBox(width: 12.w),

            // Pickup & Destination Inputs
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Pickup Location Row
                  _buildInputRow(
                    controller: controller.pickupTextController,
                    focusNode: controller.pickupFocusNode,
                    isActive: isPickupActive,
                    hint: 'Choose pickup location',
                    onTap: () => controller.setEditingPickup(true),
                    onClear: controller.clearPickup,
                  ),

                  // Divider
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: Divider(
                      height: 1.h,
                      thickness: 0.8,
                      color: AppColors.warmBeige.withOpacity(0.7),
                    ),
                  ),

                  // Destination Row
                  _buildInputRow(
                    controller: controller.dropTextController,
                    focusNode: controller.dropFocusNode,
                    isActive: !isPickupActive,
                    hint: 'Where are you going?',
                    onTap: () => controller.setEditingPickup(false),
                    onClear: controller.clearDrop,
                  ),
                ],
              ),
            ),

            SizedBox(width: 8.w),

            // Swap Button (⇅)
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                controller.swapLocations();
              },
              child: Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: AppColors.warmBeige.withOpacity(0.4),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.swap_vert_rounded,
                    color: AppColors.deepForestGreen,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildInputRow({
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool isActive,
    required String hint,
    required VoidCallback onTap,
    required VoidCallback onClear,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFE8F3ED) : Colors.transparent,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.nearBlack,
                ),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.softSlate,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            if (controller.text.isNotEmpty)
              GestureDetector(
                onTap: onClear,
                child: Padding(
                  padding: EdgeInsets.only(left: 6.w),
                  child: Icon(
                    Icons.cancel_rounded,
                    size: 18.sp,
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
