import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../data/config/appcolor.dart';
import '../../models/activity_ride_model.dart';

/// Comprehensive Ride Details & Tax Invoice Modal Sheet
class RideInvoiceDetailsSheet extends GetView {
  final ActivityRideModel ride;

  const RideInvoiceDetailsSheet({
    super.key,
    required this.ride,
  });

  static void show(BuildContext context, ActivityRideModel ride) {
    Get.bottomSheet(
      RideInvoiceDetailsSheet(ride: ride),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.88.sh,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.only(top: 10.h, bottom: 6.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.warmBeige,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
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
                ),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    width: 34.w,
                    height: 34.w,
                    decoration: const BoxDecoration(
                      color: AppColors.softWhite,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(Icons.close_rounded,
                          color: AppColors.nearBlack, size: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              child: Column(
                children: [
                  _buildVehicleBanner(),
                  SizedBox(height: 12.h),
                  _buildRouteCard(),
                  SizedBox(height: 12.h),
                  _buildDriverCard(),
                  SizedBox(height: 12.h),
                  _buildPaymentCard(),
                  SizedBox(height: 16.h),
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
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
            child: ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                Get.snackbar(
                  'Invoice Downloaded',
                  'Tax invoice for ${ride.id} has been saved to your downloads.',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: AppColors.nearBlack.withOpacity(0.88),
                  colorText: Colors.white,
                  duration: const Duration(seconds: 2),
                );
              },
              icon: const Icon(Iconsax.document_download, color: Colors.white),
              label: Text(
                'Download Invoice (PDF)',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14.sp,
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
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleBanner() {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.9)),
      ),
      child: Row(
        children: [
          Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(color: AppColors.stone, borderRadius: BorderRadius.circular(12.r)),
            child: const Center(child: Icon(Iconsax.car, color: AppColors.deepForestGreen, size: 22)),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ride.serviceName, style: TextStyle(fontFamily: 'Manrope', fontSize: 15.sp, fontWeight: FontWeight.w700, color: AppColors.nearBlack)),
                Text('${ride.distance} · ${ride.duration}', style: TextStyle(fontFamily: 'Manrope', fontSize: 12.sp, fontWeight: FontWeight.w500, color: AppColors.softSlate)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(ride.fare, style: TextStyle(fontFamily: 'Manrope', fontSize: 20.sp, fontWeight: FontWeight.w800, color: AppColors.deepForestGreen)),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(color: AppColors.freshGreen.withOpacity(0.12), borderRadius: BorderRadius.circular(6.r)),
                child: Text('Completed', style: TextStyle(fontFamily: 'Manrope', fontSize: 10.sp, fontWeight: FontWeight.w700, color: AppColors.freshGreen)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Route Taken',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.nearBlack,
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: const BoxDecoration(
                    color: AppColors.freshGreen,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pickup Location',
                        style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.softSlate)),
                    Text(ride.pickup,
                        style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.nearBlack)),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(left: 4.w, top: 2.h, bottom: 2.h),
            child: Container(width: 2.w, height: 16.h, color: AppColors.warmBeige),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: BoxDecoration(
                    color: AppColors.deepForestGreen,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Drop Location',
                        style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.softSlate)),
                    Text(ride.drop,
                        style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.nearBlack)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDriverCard() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Driver & Captain',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.nearBlack,
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                decoration: const BoxDecoration(
                  color: AppColors.stone,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    ride.driverName.characters.first,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ride.driverName,
                        style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.nearBlack)),
                    Text(ride.driverVehicleNumber,
                        style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.softSlate)),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3D6),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 15, color: Color(0xFFC9A55A)),
                    SizedBox(width: 3.w),
                    Text('${ride.driverRating}',
                        style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.nearBlack)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Paid via',
                  style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.nearBlack)),
              Text(ride.paidVia,
                  style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepForestGreen)),
            ],
          ),
          SizedBox(height: 10.h),
          _fareRow('Base Fare', ride.baseFare),
          _fareRow('Distance & Time', ride.distanceFare),
          _fareRow('Taxes & Tolls', ride.taxes),
          Divider(height: 16.h, color: AppColors.warmBeige.withOpacity(0.7)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Amount',
                  style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.nearBlack)),
              Text(ride.fare,
                  style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForestGreen)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fareRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12.sp,
                  color: AppColors.softSlate)),
          Text(value,
              style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.nearBlack)),
        ],
      ),
    );
  }
}
