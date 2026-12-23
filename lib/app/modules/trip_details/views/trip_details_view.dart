import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/widgets/sos_safety_sheet.dart';
import '../controllers/trip_details_controller.dart';
import 'widgets/trip_details_cards.dart';

/// Full-Page Trip Details & Invoice View
/// Strictly 100% `GetView<TripDetailsController>`
/// Replaces the bottom sheet with a dedicated full page matching Go Jatra design.
class TripDetailsView extends GetView<TripDetailsController> {
  const TripDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
              child: const Column(
                children: [
                  TripVehicleCard(),
                  SizedBox(height: 12),
                  TripRouteCard(),
                  SizedBox(height: 12),
                  TripDriverCard(),
                  SizedBox(height: 12),
                  TripPaymentCard(),
                ],
              ),
            ),
          ),
          _buildBottomDownloadBar(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: EdgeInsets.only(left: 14.w),
        child: Center(
          child: GestureDetector(
            key: const ValueKey('trip_details_back_btn'),
            onTap: () => Get.back(),
            child: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: AppColors.softWhite,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.warmBeige.withOpacity(0.85),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 6.r,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(Icons.arrow_back_rounded, color: AppColors.nearBlack, size: 20),
              ),
            ),
          ),
        ),
      ),
      title: Obx(() {
        final ride = controller.ride.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Trip Details & Invoice',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
              ),
            ),
            Text(
              'Ride ID: ${ride.id} · ${ride.date}',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.softSlate,
              ),
            ),
          ],
        );
      }),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: 16.w),
          child: Center(
            child: GestureDetector(
              onTap: () => controller.shareTrip(),
              child: Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: AppColors.softWhite,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.warmBeige.withOpacity(0.85),
                    width: 1.0,
                  ),
                ),
                child: const Center(
                  child: Icon(Iconsax.share, color: AppColors.deepForestGreen, size: 18),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Bottom Download Button Bar
  Widget _buildBottomDownloadBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 28.h),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Obx(() {
          final isDownloading = controller.isDownloading.value;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton.icon(
                onPressed: isDownloading ? null : () => controller.downloadInvoice(),
                icon: isDownloading
                    ? SizedBox(
                        width: 18.w,
                        height: 18.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Iconsax.document_download, color: Colors.white),
                label: Text(
                  isDownloading ? 'Generating PDF...' : 'Download Invoice (PDF)',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForestGreen,
                  minimumSize: Size(double.infinity, 50.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  elevation: 0,
                ),
              ),
              SizedBox(height: 10.h),
              OutlinedButton.icon(
                onPressed: () {
                  final rideId = controller.ride.value.id;
                  SosSafetySheet.showInfo(
                    'Raise a Complaint',
                    'Need help with Ride #$rideId? Call Grievance & Support at 9088188440 or email care@gojatra.in.',
                  );
                },
                icon: const Icon(Iconsax.message_question, color: AppColors.deepForestGreen, size: 18),
                label: Text(
                  'Raise a Complaint',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepForestGreen,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(double.infinity, 44.h),
                  side: const BorderSide(color: AppColors.deepForestGreen),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
