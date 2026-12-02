import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/widgets/sos_safety_sheet.dart';
import '../controllers/booking_controller.dart';
import '../models/ride_booking_model.dart';
import 'widgets/booking_assigned_sheet.dart';
import 'widgets/booking_map_widget.dart';
import 'widgets/booking_options_sheet.dart';
import 'widgets/booking_searching_sheet.dart';

/// Booking Confirmation & Live Ride Tracking View
class BookingView extends GetView<BookingController> {
  const BookingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          final status = controller.bookingStatus.value;

          return Stack(
            children: [
              // Seamless Full-Screen Map Background (Eliminates white gap)
              const Positioned.fill(
                child: BookingMapWidget(),
              ),

              // Back Button & Safety Header
              Positioned(
                top: 14.h,
                left: 16.w,
                right: 16.w,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (status == RideBookingStatus.searchingDriver) {
                          controller.cancelBooking();
                        } else {
                          Get.back();
                        }
                      },
                      child: Container(
                        width: 42.w,
                        height: 42.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 10.r,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            Iconsax.arrow_left,
                            color: AppColors.textPrimary,
                            size: 22.sp,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => SosSafetySheet.show(),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 10.r,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Iconsax.shield_tick,
                              size: 16.sp,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              'SOS & Safety',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Sheet State Switcher
              Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: status == RideBookingStatus.idle
                      ? const BookingOptionsSheet()
                      : status == RideBookingStatus.searchingDriver
                          ? const BookingSearchingSheet()
                          : const BookingAssignedSheet(),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
