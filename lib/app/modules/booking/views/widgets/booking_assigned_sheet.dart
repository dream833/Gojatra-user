import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/booking_controller.dart';
import '../../models/ride_booking_model.dart';

/// Bottom Sheet: Driver Assigned, Start OTP & Live Status
/// Designed with spacious, premium luxury layout (< 500 lines, 100% GetView)
class BookingAssignedSheet extends GetView<BookingController> {
  const BookingAssignedSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('assigned_sheet'),
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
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
            width: 44.w,
            height: 4.5.h,
            margin: EdgeInsets.only(bottom: 14.h),
            decoration: BoxDecoration(
              color: AppColors.warmBeige,
              borderRadius: BorderRadius.circular(3.r),
            ),
          ),

          // Captain Arriving Status Header & OTP Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Pulse Indicator & Status text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 12.w,
                          height: 12.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.deepForestGreen.withOpacity(0.2),
                          ),
                          child: Center(
                            child: Container(
                              width: 7.w,
                              height: 7.w,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.deepForestGreen,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Flexible(
                          child: Obx(() {
                            final st = controller.bookingStatus.value;
                            final title = st == RideBookingStatus.arrived
                                ? 'Captain Arrived at Pickup'
                                : st == RideBookingStatus.inTransit
                                    ? 'On Trip to Destination'
                                    : st == RideBookingStatus.completed
                                        ? 'Ride Completed!'
                                        : 'Captain on the way';
                            return Text(
                              title,
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 15.5.sp,
                                fontWeight: FontWeight.w800,
                                color: AppColors.nearBlack,
                                letterSpacing: -0.3,
                              ),
                              overflow: TextOverflow.ellipsis,
                            );
                          }),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    Padding(
                      padding: EdgeInsets.only(left: 20.w),
                      child: Obx(() {
                        final st = controller.bookingStatus.value;
                        final sub = st == RideBookingStatus.inTransit ||
                                st == RideBookingStatus.completed
                            ? 'Heading to ${controller.dropoffAddress.value}'
                            : 'Pickup: ${controller.pickupAddress.value}';
                        return Text(
                          sub,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.softSlate,
                          ),
                          overflow: TextOverflow.ellipsis,
                        );
                      }),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 10.w),

              // Prominent Luxury OTP Box
              Container(
                width: 86.w,
                padding: EdgeInsets.symmetric(vertical: 8.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFF0FDF4),
                      AppColors.deepForestGreen.withOpacity(0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: AppColors.deepForestGreen.withOpacity(0.35),
                    width: 1.2.w,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepForestGreen.withOpacity(0.06),
                      blurRadius: 10.r,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'START OTP',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForestGreen,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Obx(
                      () => Text(
                        controller.otp.value,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColors.deepForestGreen,
                          letterSpacing: 2.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // Spacious & Premium Captain Details Card
          Container(
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF9F6),
              borderRadius: BorderRadius.circular(22.r),
              border: Border.all(
                color: AppColors.warmBeige.withOpacity(0.9),
                width: 1.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12.r,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Larger Captain Avatar with Verified Badge
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 52.r,
                      height: 52.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0A6838), AppColors.deepForestGreen],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(color: Colors.white, width: 2.w),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.deepForestGreen.withOpacity(0.2),
                            blurRadius: 6.r,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Obx(
                          () => Text(
                            controller.captainName.value.isNotEmpty
                                ? controller.captainName.value[0]
                                : 'C',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Verified badge
                    Positioned(
                      bottom: -1.h,
                      right: -2.w,
                      child: Container(
                        padding: EdgeInsets.all(1.5.r),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.verified_rounded,
                          size: 15.sp,
                          color: const Color(0xFF2563EB),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(width: 12.w),

                // Captain Name, Rating & Vehicle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Obx(
                              () => Text(
                                controller.captainName.value,
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.nearBlack,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          // Rating pill
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border.all(
                                color: const Color(0xFFF59E0B).withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Iconsax.star1,
                                  size: 11.sp,
                                  color: const Color(0xFFD97706),
                                ),
                                SizedBox(width: 2.w),
                                Obx(
                                  () => Text(
                                    '${controller.captainRating.value}',
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      fontSize: 10.5.sp,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFFB45309),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 4.h),

                      // Vehicle Name & Plate
                      Obx(
                        () => Text(
                          '${controller.selectedService.value.name} • ${controller.vehicleNumber.value}',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.softSlate,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      SizedBox(height: 4.h),

                      // Phone display
                      GestureDetector(
                        onTap: () => controller.callCaptain(),
                        child: Row(
                          children: [
                            Icon(
                              Iconsax.call,
                              size: 12.sp,
                              color: AppColors.deepForestGreen,
                            ),
                            SizedBox(width: 4.w),
                            Flexible(
                              child: Obx(
                                () => Text(
                                  controller.captainPhone.value,
                                  style: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.deepForestGreen,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(width: 8.w),

                // Call & Message Quick Actions (Bigger buttons)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildActionCircle(
                      icon: Iconsax.call,
                      color: AppColors.deepForestGreen,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        controller.callCaptain();
                      },
                    ),
                    SizedBox(width: 6.w),
                    _buildActionCircle(
                      icon: Iconsax.message,
                      color: const Color(0xFF2563EB),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        controller.messageCaptain();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 14.h),

          // Security & Safety assurance line
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: AppColors.stone.withOpacity(0.6),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Icon(
                  Iconsax.shield_tick,
                  size: 16.sp,
                  color: AppColors.deepForestGreen,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'Trip protected by GoJatra Safety Shield • SOS 24/7',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.nearBlack,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 14.h),

          // Pay Directly via Captain's UPI QR (when uploaded by Captain)
          Obx(() {
            final qrUrl = controller.captainUpiQrUrl.value;
            final upiId = controller.captainUpiId.value;
            if (qrUrl.isEmpty && upiId.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: ElevatedButton.icon(
                onPressed: () {
                  Get.dialog(
                    AlertDialog(
                      title: const Text('Pay Captain via UPI QR'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (qrUrl.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12.r),
                              child: Image.network(
                                qrUrl,
                                width: 200.w,
                                height: 200.w,
                                fit: BoxFit.contain,
                              ),
                            ),
                          if (upiId.isNotEmpty) ...[
                            SizedBox(height: 10.h),
                            SelectableText(
                              'UPI ID: $upiId',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontWeight: FontWeight.w700,
                                fontSize: 13.sp,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () {
                                      final uri = Uri(
                                        scheme: 'tez',
                                        host: 'upi',
                                        path: '/pay',
                                        queryParameters: {
                                          'pa': upiId,
                                          'pn': controller.captainName.value,
                                          'am': controller.finalFare
                                              .toStringAsFixed(2),
                                          'cu': 'INR',
                                          'tn': 'Go Jatra Ride',
                                        },
                                      );
                                      launchUrl(
                                        uri,
                                        mode: LaunchMode.externalApplication,
                                      );
                                    },
                                    child: const Text('GPay'),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () {
                                      final uri = Uri(
                                        scheme: 'phonepe',
                                        host: 'pay',
                                        queryParameters: {
                                          'pa': upiId,
                                          'pn': controller.captainName.value,
                                          'am': controller.finalFare
                                              .toStringAsFixed(2),
                                          'cu': 'INR',
                                          'tn': 'Go Jatra Ride',
                                        },
                                      );
                                      launchUrl(
                                        uri,
                                        mode: LaunchMode.externalApplication,
                                      );
                                    },
                                    child: const Text('PhonePe'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                      actions: [
                        if (upiId.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: upiId));
                              Get.snackbar('Copied', 'UPI ID copied to clipboard.');
                            },
                            child: const Text('Copy UPI ID'),
                          ),
                        TextButton(
                          onPressed: () => Get.back(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Iconsax.scan_barcode, color: Colors.white),
                label: Text(
                  'Pay Captain UPI QR · ₹${controller.finalFare.round()}',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForestGreen,
                  minimumSize: Size(double.infinity, 46.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                ),
              ),
            );
          }),

          // Cancel Action (hidden once ride is in transit or completed)
          Obx(() {
            final st = controller.bookingStatus.value;
            if (st == RideBookingStatus.inTransit ||
                st == RideBookingStatus.completed) {
              return const SizedBox.shrink();
            }
            return GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                controller.openCancelReasonSheet();
              },
              child: Container(
                width: double.infinity,
                height: 48.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: const Color(0xFFEF4444).withOpacity(0.4),
                    width: 1.2.w,
                  ),
                ),
                child: Center(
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
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActionCircle({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          shape: BoxShape.circle,
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1.w,
          ),
        ),
        child: Center(
          child: Icon(
            icon,
            size: 18.sp,
            color: color,
          ),
        ),
      ),
    );
  }
}
