import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../data/config/app_typography.dart';
import '../../../../data/config/appcolor.dart';
import '../../../home/views/widgets/vehicle_art_icon.dart';
import '../../controllers/booking_controller.dart';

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

                // Book Ride Action Button
                GestureDetector(
                  onTap: () => controller.startBooking(),
                  child: Container(
                    width: double.infinity,
                    height: 52.h,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.35),
                          blurRadius: 14.r,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Book ${controller.selectedService.value.name}',
                              style: AppTypography.primaryAction(fontSize: 16.sp),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              '•  ₹${controller.finalFare.toInt()}',
                              style: AppTypography.price(
                                color: Colors.white,
                                fontSize: 16.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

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
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 6.w),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.deepForestGreen
                    : AppColors.stone, // Stone #F0EDE5
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(
                  color: isSelected
                      ? AppColors.deepForestGreen
                      : AppColors.warmBeige, // Warm Beige #DED7C9
                  width: isSelected ? 1.5.w : 1.0.w,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.deepForestGreen.withOpacity(0.28),
                          blurRadius: 12.r,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Badge (e.g. FASTEST, POPULAR, AC COMFORT)
                  if (service.badgeText != null)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.champagneGold // Champagne Gold #C9A55A
                            : const Color(0xFFE4DEC8),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        service.badgeText!,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 8.5.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.nearBlack,
                          letterSpacing: 0.3,
                        ),
                      ),
                    )
                  else
                    SizedBox(height: 14.h),

                  SizedBox(height: 6.h),

                  // Premium Vector Vehicle Icon
                  VehicleArtIcon(
                    id: service.id,
                    color: isSelected ? Colors.white : AppColors.deepForestGreen,
                    size: 32.sp,
                  ),

                  SizedBox(height: 8.h),

                  // Service Name
                  Text(
                    service.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.nearBlack,
                    ),
                  ),

                  SizedBox(height: 2.h),

                  // ETA
                  Text(
                    service.eta,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppColors.champagneGold
                          : AppColors.softSlate,
                    ),
                  ),

                  SizedBox(height: 4.h),

                  // Price
                  Text(
                    '₹${service.price.toInt()}',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14.sp,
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
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(
                  Iconsax.wallet_3,
                  size: 18.sp,
                  color: AppColors.primary,
                ),
                SizedBox(width: 8.w),
                Flexible(
                  child: Text(
                    controller.paymentMethod.value,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  '${controller.couponCode.value} (-₹${controller.discountAmount.value.toInt()})',
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.accent,
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              Icon(
                Iconsax.arrow_right_3,
                size: 14.sp,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
