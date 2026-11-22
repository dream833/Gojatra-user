import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../../home/views/widgets/vehicle_art_icon.dart';
import '../../controllers/booking_controller.dart';

class BookingSearchingSheet extends GetView<BookingController> {
  const BookingSearchingSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('searching_sheet'),
      width: double.infinity,
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 24.r,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Radar Pulse Simulation
          SizedBox(
            width: 70.w,
            height: 70.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 60.w,
                  height: 60.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                ),
                VehicleArtIcon(
                  id: controller.selectedService.value.id,
                  color: AppColors.deepForestGreen,
                  size: 26.sp,
                ),
              ],
            ),
          ),

          SizedBox(height: 18.h),

          Text(
            'Finding Nearest Captain...',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'Connecting with top-rated nearby captains for your ride',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
          ),

          SizedBox(height: 24.h),

          // Cancel Search Button
          GestureDetector(
            onTap: () => controller.cancelBooking(),
            child: Container(
              width: double.infinity,
              height: 48.h,
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.border, width: 1.w),
              ),
              child: Center(
                child: Text(
                  'Cancel Request',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
