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

                // Vehicle Selection Row Header + Route Distance/Duration Pill
                Obx(() {
                  final dist = controller.routeDistanceKm.value;
                  final selected = controller.selectedService.value;
                  final mins = selected.tripDurationMinutes > 0
                      ? selected.tripDurationMinutes
                      : controller.routeDurationMin.value;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Available Options',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (dist > 0)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 9.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEBF2ED),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            '${dist.toStringAsFixed(1)} km Â· $mins min',
                            style: TextStyle(
                                                            fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepForestGreen,
                            ),
                          ),
                        ),
                    ],
                  );
                }),
                SizedBox(height: 10.h),

                Obx(() {
                  final due = controller.pendingDueAmount.value;
                  if (due <= 0) return const SizedBox.shrink();
                  return Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(bottom: 10.h),
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: const Color(0xFFF59E0B)),
                    ),
                    child: Text(
                      'Includes â‚¹${due.toStringAsFixed(0)} pending cancellation due in this ride fare.',
                      style: TextStyle(
                                                fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF92400E),
                      ),
                    ),
                  );
                }),

                _buildVehicleOptions(),

                Obx(() {
                  if (controller.availableVehicles.isEmpty &&
                      !controller.isLoadingEstimate.value) {
                    return SizedBox(height: 16.h);
                  }
                  return Column(
                    children: [
                      SizedBox(height: 14.h),

                      // Payment & Coupon Bar
                      _buildPaymentAndCouponRow(),

                      SizedBox(height: 16.h),

                      // Slide to Accept / Book Action Button
                      SlideToBookButton(
                        onConfirm: () => controller.startBooking(),
                        serviceName: controller.selectedService.value.name,
                        fare: controller.finalFare,
                      ),

                      SizedBox(height: 18.h),
                    ],
                  );
                }),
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
              Icon(Iconsax.location, size: 14.sp, color: AppColors.primary),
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
                Container(width: 2.w, height: 14.h, color: AppColors.border),
              ],
            ),
          ),
          Row(
            children: [
              Icon(Iconsax.routing, size: 14.sp, color: AppColors.accent),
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
    return Obx(() {
      if (controller.isLoadingEstimate.value) {
        return SizedBox(
          height: 106.h,
          child: Row(
            children: List.generate(
              3,
              (_) => Expanded(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  decoration: BoxDecoration(
                    color: AppColors.stone,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: AppColors.warmBeige),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      if (controller.availableVehicles.isEmpty) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: AppColors.stone,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.warmBeige),
          ),
          child: Row(
            children: [
              Icon(
                Iconsax.info_circle,
                color: AppColors.deepForestGreen,
                size: 20.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  controller.estimateError.value.isNotEmpty
                      ? controller.estimateError.value
                      : 'Sorry, we will be available soon in your area.',
                  style: TextStyle(
                                        fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nearBlack,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      final vehicles = controller.availableVehicles;
      final selectedId = controller.selectedService.value.id;
      return SizedBox(
        height: 126.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: vehicles.length,
          separatorBuilder: (_, _) => SizedBox(width: 8.w),
          itemBuilder: (context, index) {
            final service = vehicles[index];
            final isSelected = selectedId == service.id;
            final cardWidth = vehicles.length <= 3
                ? (MediaQuery.of(context).size.width - 52.w) / vehicles.length
                : 116.w;

            return GestureDetector(
              onTap: () => controller.selectVehicle(service),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                width: cardWidth,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 6.w),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.deepForestGreen
                      : AppColors.stone,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.deepForestGreen
                        : AppColors.warmBeige,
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (service.badgeText != null)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 1.5.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.champagneGold
                              : const Color(0xFFE4DEC8),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          service.badgeText!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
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

                    if (service.iconImage != null &&
                        service.iconImage!.trim().isNotEmpty)
                      Image.network(
                        service.iconImage!.trim(),
                        width: 24.sp,
                        height: 24.sp,
                        cacheWidth: 96,
                        cacheHeight: 96,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => VehicleArtIcon(
                          id: service.id,
                          color: isSelected
                              ? Colors.white
                              : AppColors.deepForestGreen,
                          size: 22.sp,
                        ),
                      )
                    else
                      VehicleArtIcon(
                        id: service.id,
                        color: isSelected
                            ? Colors.white
                            : AppColors.deepForestGreen,
                        size: 22.sp,
                      ),

                    SizedBox(height: 4.h),

                    Text(
                      service.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                                                fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: isSelected ? Colors.white : AppColors.nearBlack,
                      ),
                    ),

                    SizedBox(height: 2.h),

                    Text(
                      service.eta.isNotEmpty
                          ? '${service.eta} Â· ${service.capacity}s'
                          : '${service.capacity} ${service.capacity == 1 ? 'seat' : 'seats'}',
                      style: TextStyle(
                                                fontSize: 9.5.sp,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white.withOpacity(0.8)
                            : AppColors.softSlate,
                      ),
                    ),

                    SizedBox(height: 2.h),

                    Text(
                      'â‚¹${service.price.toInt()}',
                      style: TextStyle(
                                                fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: isSelected
                            ? AppColors.champagneGold
                            : AppColors.nearBlack,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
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
                          ? '${controller.couponCode.value} (-â‚¹${controller.discountAmount.value.toInt()})'
                          : 'Apply Promo',
                      style: TextStyle(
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
