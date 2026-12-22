import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../../home/views/widgets/vehicle_art_icon.dart';
import '../../controllers/booking_controller.dart';
import 'slide_to_book_button.dart';

/// Bottom Sheet: Route Confirmation, Vehicle Options & Book Button
class BookingOptionsSheet extends GetView<BookingController> {
  const BookingOptionsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('idle_sheet'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20.r,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: EdgeInsets.only(top: 10.h, bottom: 8.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Route Locations
                _buildRouteLocationPill(),

                SizedBox(height: 14.h),

                // Vehicle Selection Row
                Text(
                  'Available Options',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 10.h),

                _buildVehicleOptions(),

                SizedBox(height: 14.h),

                // Payment & Coupon Bar
                _buildPaymentAndCouponRow(),

                SizedBox(height: 16.h),

                // Slide to Accept / Book Action Button
                Obx(() => SlideToBookButton(
                  onConfirm: () => controller.startBooking(),
                  serviceName: controller.selectedService.value.name,
                  fare: controller.finalFare,
                )),

                SizedBox(height: 18.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteLocationPill() {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border, width: 1.w),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Iconsax.location,
                size: 14.sp,
                color: AppColors.primary,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  controller.pickupAddress.value,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
            child: Row(
              children: [
                Container(
                  width: 2.w,
                  height: 14.h,
                  color: AppColors.border,
                ),
              ],
            ),
          ),
          Row(
            children: [
              Icon(
                Iconsax.routing,
                size: 14.sp,
                color: AppColors.accent,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  controller.dropoffAddress.value,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleOptions() {
    return Row(
      children: controller.availableVehicles.map((service) {
        final isSelected = controller.selectedService.value.id == service.id;

        return Expanded(
          child: GestureDetector(
            onTap: () => controller.selectVehicle(service),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              margin: EdgeInsets.symmetric(horizontal: 3.w),
              padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 4.w),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.deepForestGreen
                    : AppColors.stone, // Stone #F0EDE5
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: isSelected
                      ? AppColors.deepForestGreen
                      : AppColors.warmBeige, // Warm Beige #DED7C9
                  width: isSelected ? 1.5.w : 1.0.w,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.deepForestGreen.withOpacity(0.24),
                          blurRadius: 10.r,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Compact Badge (e.g. FASTEST, POPULAR, AC COMFORT)
                  if (service.badgeText != null)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.champagneGold // Champagne Gold #C9A55A
                            : const Color(0xFFE4DEC8),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        service.badgeText!,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 8.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.nearBlack,
                          letterSpacing: 0.2,
                        ),
                      ),
                    )
                  else
                    SizedBox(height: 11.h),

                  SizedBox(height: 4.h),

                  // Sleek Vector Vehicle Icon (scaled down to shrink card height)
                  VehicleArtIcon(
                    id: service.id,
                    color: isSelected ? Colors.white : AppColors.deepForestGreen,
                    size: 24.sp,
                  ),

                  SizedBox(height: 4.h),

                  // Service Name
                  Text(
                    service.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.nearBlack,
                    ),
                  ),

                  SizedBox(height: 1.h),

                  // ETA
                  Text(
                    service.eta,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppColors.champagneGold
                          : AppColors.softSlate,
                    ),
                  ),

                  SizedBox(height: 2.h),

                  // Price
                  Text(
                    '₹${service.price.toInt()}',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : AppColors.nearBlack,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPaymentAndCouponRow() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.border.withOpacity(0.8),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: InkWell(
              onTap: () => controller.showPaymentPickerSheet(),
              borderRadius: BorderRadius.circular(8.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                child: Row(
                  children: [
                    Icon(
                      Iconsax.wallet_3,
                      size: 20.sp,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Obx(
                        () => Text(
                          controller.paymentMethod.value,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16.sp,
                      color: AppColors.softSlate,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          InkWell(
            onTap: () => controller.showPromoPickerSheet(),
            borderRadius: BorderRadius.circular(8.r),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.accentLight,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Obx(
                    () => Text(
                      controller.discountAmount.value > 0
                          ? '${controller.couponCode.value} (-₹${controller.discountAmount.value.toInt()})'
                          : 'Apply Promo',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                Icon(
                  Iconsax.arrow_right_3,
                  size: 15.sp,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
