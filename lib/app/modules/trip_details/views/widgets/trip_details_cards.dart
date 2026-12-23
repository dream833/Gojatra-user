import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/trip_details_controller.dart';

/// Cards collection for Trip Details & Invoice view
/// Strictly 100% `GetView<TripDetailsController>`

/// 1. Vehicle Banner Card
class TripVehicleCard extends GetView<TripDetailsController> {
  const TripVehicleCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ride = controller.ride.value;
      return Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: AppColors.stone,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: const Center(
                child: Icon(Iconsax.car, size: 24, color: AppColors.deepForestGreen),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ride.serviceName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                                            fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.nearBlack,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '${ride.distance} Â· ${ride.duration}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                                            fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.softSlate,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  ride.fare,
                  style: TextStyle(
                                        fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.nearBlack,
                  ),
                ),
                SizedBox(height: 3.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    'Completed',
                    style: TextStyle(
                                            fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF075B30),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

/// 2. Route Taken Card
class TripRouteCard extends GetView<TripDetailsController> {
  const TripRouteCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ride = controller.ride.value;
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Route Taken',
              style: TextStyle(
                                fontSize: 14.5.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 14.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 10.w,
                      height: 10.w,
                      decoration: const BoxDecoration(
                        color: AppColors.freshGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 2.w,
                      height: 34.h,
                      color: AppColors.warmBeige,
                    ),
                    Container(
                      width: 10.w,
                      height: 10.w,
                      decoration: BoxDecoration(
                        color: AppColors.deepForestGreen,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pickup Location',
                        style: TextStyle(
                                                    fontSize: 11.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.softSlate,
                        ),
                      ),
                      Text(
                        ride.pickup,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                                                    fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.nearBlack,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      Text(
                        'Drop Location',
                        style: TextStyle(
                                                    fontSize: 11.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.softSlate,
                        ),
                      ),
                      Text(
                        ride.drop,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                                                    fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.nearBlack,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

/// 3. Driver & Captain Card
class TripDriverCard extends GetView<TripDetailsController> {
  const TripDriverCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ride = controller.ride.value;
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Driver & Captain',
              style: TextStyle(
                                fontSize: 14.5.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                CircleAvatar(
                  radius: 22.r,
                  backgroundColor: AppColors.stone,
                  child: Text(
                    ride.driverName.isNotEmpty ? ride.driverName[0] : 'R',
                    style: TextStyle(
                                            fontSize: 17.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ride.driverName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                                                    fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.nearBlack,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        ride.driverVehicleNumber,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                                                    fontSize: 12.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.softSlate,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF9E7),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: const Color(0xFFF9E79F)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, size: 16, color: Color(0xFFF39C12)),
                      SizedBox(width: 4.w),
                      Text(
                        ride.driverRating.toString(),
                        style: TextStyle(
                                                    fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.nearBlack,
                        ),
                      ),
                    ],
                  ),
                ),
                if (ride.status.name.toLowerCase() != 'completed') ...[
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: () => controller.callDriver(),
                    child: Container(
                      width: 36.w,
                      height: 36.w,
                      decoration: BoxDecoration(
                        color: AppColors.deepForestGreen.withOpacity(0.10),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(Icons.phone_rounded, color: AppColors.deepForestGreen, size: 18),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (ride.status.name.toLowerCase() == 'completed') ...[
              SizedBox(height: 14.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: AppColors.warmIvory,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: AppColors.warmBeige),
                ),
                child: ride.userRating != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, size: 18, color: Color(0xFFF59E0B)),
                                  SizedBox(width: 4.w),
                                  Text(
                                    'Your Rating: ${ride.userRating!.toStringAsFixed(1)} â˜…',
                                    style: TextStyle(
                                                                            fontSize: 13.sp,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.deepForestGreen,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () => controller.openRateRideSheet(),
                                child: Text(
                                  'Edit',
                                  style: TextStyle(
                                                                        fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.deepForestGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if ((ride.userReviewTags ?? '').isNotEmpty) ...[
                            SizedBox(height: 4.h),
                            Text(
                              ride.userReviewTags!,
                              style: TextStyle(
                                                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.softSlate,
                              ),
                            ),
                          ],
                          if ((ride.userReview ?? '').isNotEmpty) ...[
                            SizedBox(height: 4.h),
                            Text(
                              'â€œ${ride.userReview!}â€',
                              style: TextStyle(
                                                                fontSize: 12.5.sp,
                                color: AppColors.nearBlack,
                              ),
                            ),
                          ],
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'How was your ride with ${ride.driverName}?',
                              style: TextStyle(
                                                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.nearBlack,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          ElevatedButton.icon(
                            onPressed: () => controller.openRateRideSheet(),
                            icon: const Icon(Icons.star_rounded, size: 16, color: Colors.white),
                            label: Text(
                              'Rate & Review',
                              style: TextStyle(
                                                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.deepForestGreen,
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

/// 4. Payment Breakdown Card
class TripPaymentCard extends GetView<TripDetailsController> {
  const TripPaymentCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ride = controller.ride.value;
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Paid via',
                  style: TextStyle(
                                        fontSize: 14.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nearBlack,
                  ),
                ),
                Flexible(
                  child: Text(
                    ride.paidVia,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                                            fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            _buildFareRow('Base Fare', ride.baseFare),
            SizedBox(height: 8.h),
            _buildFareRow('Distance & Time', ride.distanceFare),
            SizedBox(height: 8.h),
            _buildFareRow('Taxes & Tolls', ride.taxes),
            SizedBox(height: 12.h),
            Divider(color: AppColors.warmBeige.withOpacity(0.85), height: 1.h),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: TextStyle(
                                        fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.nearBlack,
                  ),
                ),
                Text(
                  ride.fare,
                  style: TextStyle(
                                        fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForestGreen,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFareRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
                            fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.softSlate,
            ),
          ),
        ),
        Text(
          amount,
          style: TextStyle(
                        fontSize: 13.5.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.nearBlack,
          ),
        ),
      ],
    );
  }
}
