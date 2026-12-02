import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/booking_controller.dart';

/// Bottom Sheet: Ask user for cancellation reason before cancelling ride
/// Strictly 100% GetView (< 500 lines)
class CancelRideReasonSheet extends GetView<BookingController> {
  const CancelRideReasonSheet({super.key});

  static Future<void> show() {
    return Get.bottomSheet<void>(
      const CancelRideReasonSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: 0.85.sh),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 28.r,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: EdgeInsets.only(top: 10.h, bottom: 6.h),
            width: 44.w,
            height: 4.5.h,
            decoration: BoxDecoration(
              color: AppColors.warmBeige,
              borderRadius: BorderRadius.circular(3.r),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cancel Ride',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.nearBlack,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Please select a reason for cancelling',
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
                SizedBox(width: 8.w),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: AppColors.stone.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(Icons.close_rounded, size: 18, color: AppColors.nearBlack),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1.h, thickness: 0.8, color: AppColors.warmBeige.withOpacity(0.7)),

          // Scrollable Reasons List
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Free cancellation alert pill
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: AppColors.deepForestGreen.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Iconsax.info_circle, size: 18.sp, color: AppColors.deepForestGreen),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            'Free Cancellation: No fee charged since captain was recently assigned.',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.deepForestGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 14.h),

                  // Radio selection reasons
                  Obx(() {
                    return Column(
                      children: controller.cancelReasons.map((reason) {
                        final isSelected = controller.selectedCancelReason.value == reason;
                        return Container(
                          margin: EdgeInsets.only(bottom: 8.h),
                          child: Material(
                            color: isSelected
                                ? AppColors.deepForestGreen.withOpacity(0.06)
                                : AppColors.softWhite,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.deepForestGreen
                                    : AppColors.warmBeige.withOpacity(0.8),
                                width: isSelected ? 1.4 : 1.0,
                              ),
                            ),
                            child: RadioListTile<String>(
                              value: reason,
                              groupValue: controller.selectedCancelReason.value,
                              activeColor: AppColors.deepForestGreen,
                              contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 0),
                              title: Text(
                                reason,
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 13.5.sp,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  color: isSelected ? AppColors.nearBlack : AppColors.softSlate,
                                ),
                              ),
                              onChanged: (val) {
                                HapticFeedback.selectionClick();
                                if (val != null) {
                                  controller.selectedCancelReason.value = val;
                                }
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  }),

                  // Optional notes input if "Other reason" is selected
                  Obx(() {
                    if (controller.selectedCancelReason.value != 'Other reason') {
                      return const SizedBox.shrink();
                    }
                    return Container(
                      margin: EdgeInsets.only(top: 6.h, bottom: 8.h),
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      decoration: BoxDecoration(
                        color: AppColors.softWhite,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: AppColors.warmBeige),
                      ),
                      child: TextField(
                        controller: controller.otherCancelReasonController,
                        maxLines: 2,
                        style: TextStyle(fontFamily: 'Manrope', fontSize: 13.sp),
                        decoration: InputDecoration(
                          hintText: 'Tell us more (optional)...',
                          hintStyle: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12.5.sp,
                            color: AppColors.softSlate,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // Bottom Action Buttons
          Container(
            padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10.r,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // "Keep My Ride" (Primary Green Action)
                ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForestGreen,
                    minimumSize: Size(double.infinity, 50.h),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  child: Text(
                    "Don't Cancel · Keep Ride",
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),

                SizedBox(height: 10.h),

                // "Confirm Cancellation" (Red Text Action)
                OutlinedButton(
                  onPressed: () => controller.confirmCancellation(),
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(double.infinity, 48.h),
                    side: BorderSide(
                      color: const Color(0xFFEF4444).withOpacity(0.4),
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  child: Text(
                    'Cancel Ride',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
