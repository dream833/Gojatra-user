import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../data/config/app_typography.dart';
import '../../../data/config/appcolor.dart';
import '../controllers/booking_controller.dart';
import '../models/ride_booking_model.dart';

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
              // Top Map Simulation Background
              Column(
                children: [
                  _buildMapSimulation(),
                  const Spacer(),
                ],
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
                    Container(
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
                  ],
                ),
              ),

              // Bottom Sheet State Switcher
              Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: status == RideBookingStatus.idle
                      ? _buildBookingSheet()
                      : status == RideBookingStatus.searchingDriver
                          ? _buildSearchingDriverSheet()
                          : _buildDriverAssignedSheet(),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildMapSimulation() {
    return Container(
      width: double.infinity,
      height: 380.h,
      decoration: BoxDecoration(
        color: const Color(0xFFE5ECE7),
        border: Border(
          bottom: BorderSide(
            color: AppColors.border,
            width: 1.w,
          ),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Stylized Road Lines
          CustomPaint(
            size: Size(double.infinity, 380.h),
            painter: _RouteMapPainter(),
          ),

          // Pickup Pin
          Positioned(
            top: 90.h,
            left: 70.w,
            child: _buildLocationMarker(
              label: 'Pickup',
              color: AppColors.primary,
              icon: Iconsax.location,
            ),
          ),

          // Dropoff Pin
          Positioned(
            top: 180.h,
            right: 80.w,
            child: _buildLocationMarker(
              label: 'Destination',
              color: AppColors.accent,
              icon: Iconsax.routing,
            ),
          ),

          // Nearby Vehicles Simulation
          Positioned(
            top: 130.h,
            left: 140.w,
            child: _buildVehicleMarker(Iconsax.routing, AppColors.primary),
          ),
          Positioned(
            top: 160.h,
            left: 200.w,
            child: _buildVehicleMarker(Iconsax.car, AppColors.accentOrange),
          ),
          Positioned(
            top: 100.h,
            right: 130.w,
            child: _buildVehicleMarker(Iconsax.car, const Color(0xFF2563EB)),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationMarker({
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 8.r,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        Icon(
          icon,
          size: 34.sp,
          color: color,
        ),
      ],
    );
  }

  Widget _buildVehicleMarker(IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(6.r),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        icon,
        size: 16.sp,
        color: color,
      ),
    );
  }

  Widget _buildBookingSheet() {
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
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryLight : Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 2.w : 1.w,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    service.icon,
                    size: 28.sp,
                    color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    service.name,
                    style: AppTypography.rideType(fontSize: 12.sp),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    service.eta,
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '₹${service.price.toInt()}',
                    style: AppTypography.price(
                      fontSize: 13.sp,
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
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

  Widget _buildSearchingDriverSheet() {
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
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
                Icon(
                  controller.selectedService.value.icon,
                  size: 28.sp,
                  color: AppColors.primary,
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
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.textSecondary,
            ),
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

  Widget _buildDriverAssignedSheet() {
    return Container(
      key: const ValueKey('assigned_sheet'),
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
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
          // Captain Arriving Header & OTP
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8.w,
                        height: 8.w,
                        decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Captain Arriving in 2 mins',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Arriving at pickup point',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),

              // OTP Badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      'START OTP',
                      style: TextStyle(
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      controller.otp.value,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // Captain Details Card
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.border, width: 1.w),
            ),
            child: Row(
              children: [
                // Captain Avatar
                CircleAvatar(
                  radius: 24.r,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    controller.captainName.value[0],
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            controller.captainName.value,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentYellow.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Iconsax.star,
                                  size: 12.sp,
                                  color: const Color(0xFFD97706),
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  controller.captainRating.value.toString(),
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFFD97706),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        '${controller.selectedService.value.name} • ${controller.vehicleNumber.value}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Call & Message Quick Actions
                Row(
                  children: [
                    _buildCircleActionButton(Iconsax.call, AppColors.primary),
                    SizedBox(width: 8.w),
                    _buildCircleActionButton(Iconsax.message, AppColors.info),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 16.h),

          // Cancel or Done Action
          GestureDetector(
            onTap: () => controller.cancelBooking(),
            child: Container(
              width: double.infinity,
              height: 46.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.error.withOpacity(0.4), width: 1.w),
              ),
              child: Center(
                child: Text(
                  'Cancel Ride',
                  style: TextStyle(
                    fontSize: 13.sp,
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

  Widget _buildCircleActionButton(IconData icon, Color color) {
    return Container(
      width: 38.w,
      height: 38.w,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          icon,
          size: 18.sp,
          color: color,
        ),
      ),
    );
  }
}

class _RouteMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Background Grid
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..strokeWidth = 1.2;

    for (double i = 0; i < size.width; i += 32) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), gridPaint);
    }
    for (double i = 0; i < size.height; i += 32) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), gridPaint);
    }

    // Stylized Road Route
    final routePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    path.moveTo(70, 90);
    path.cubicTo(120, 90, 100, 160, 170, 150);
    path.cubicTo(220, 140, 240, 200, size.width - 80, 180);

    canvas.drawPath(path, routePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
