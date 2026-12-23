import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../../activity/controllers/activity_controller.dart';
import '../../../activity/models/activity_ride_model.dart';

/// Professional Activity Tab with Active Rides and Completed Rides:
/// - Tab 0 (Active Rides): "Now Book a ride" with sleek illustration & quick action
/// - Tab 1 (Completed Rides): Cards with Ride ID, vehicle, route, fare, and "Invoice â€º"
class HomeActivityTab extends GetView<ActivityController> {
  const HomeActivityTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure ActivityController is initialized
    final ctrl = Get.isRegistered<ActivityController>()
        ? Get.find<ActivityController>()
        : Get.put(ActivityController());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Header Title
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 4.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Activity',
                style: TextStyle(
                                    fontSize: 22.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.nearBlack,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'Active rides and past trip receipts',
                style: TextStyle(
                                    fontSize: 12.5.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.softSlate,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 12.h),

        // 2. Segmented Two Tabs (Active Rides vs Completed Rides)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Obx(() {
            final activeTab = ctrl.selectedTab.value;
            return Container(
              height: 46.h,
              padding: EdgeInsets.all(4.r),
              decoration: BoxDecoration(
                color: AppColors.stone,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.warmBeige.withOpacity(0.8)),
              ),
              child: Row(
                children: [
                  _buildTabItem(
                    label: 'Active Rides',
                    isActive: activeTab == 0,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      ctrl.changeTab(0);
                    },
                  ),
                  _buildTabItem(
                    label: 'Completed',
                    isActive: activeTab == 1,
                    count: ctrl.completedRides.length,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      ctrl.changeTab(1);
                    },
                  ),
                ],
              ),
            );
          }),
        ),

        SizedBox(height: 12.h),

        // 3. Tab Body
        Expanded(
          child: Obx(() {
            if (ctrl.selectedTab.value == 0) {
              return _buildActiveRidesView(context, ctrl);
            } else {
              return _buildCompletedRidesView(context, ctrl);
            }
          }),
        ),
      ],
    );
  }

  // ===========================================================================
  // ACTIVE RIDES VIEW ("Now Book a ride")
  // ===========================================================================
  Widget _buildActiveRidesView(BuildContext context, ActivityController ctrl) {
    if (ctrl.activeRides.isNotEmpty) {
      return ListView.builder(
        padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 88.h),
        itemCount: ctrl.activeRides.length,
        itemBuilder: (context, idx) =>
            _buildRideCard(context, ctrl, ctrl.activeRides[idx]),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 88.h),
      child: Center(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
          decoration: BoxDecoration(
            color: AppColors.softWhite,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(
              color: AppColors.warmBeige.withOpacity(0.85),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 14.r,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68.w,
                height: 68.w,
                decoration: BoxDecoration(
                  color: AppColors.stone,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.warmBeige.withOpacity(0.8),
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Iconsax.car,
                    size: 34,
                    color: AppColors.deepForestGreen,
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'No active ride right now',
                style: TextStyle(
                                    fontSize: 16.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.nearBlack,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Need to travel? Book your ride with verified captains and upfront clear fares.',
                textAlign: TextAlign.center,
                style: TextStyle(
                                    fontSize: 12.5.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.softSlate,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 22.h),
              ElevatedButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  ctrl.bookNewRide();
                },
                icon: const Icon(Iconsax.routing, color: Colors.white, size: 18),
                label: Text(
                  'Now Book a ride',
                  style: TextStyle(
                                        fontSize: 14.5.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForestGreen,
                  minimumSize: Size(double.infinity, 50.h),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // COMPLETED RIDES VIEW (Ride ID, details, Invoice with arrow)
  // ===========================================================================
  Widget _buildCompletedRidesView(
      BuildContext context, ActivityController ctrl) {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 96.h),
      itemCount: ctrl.completedRides.length,
      separatorBuilder: (context, index) => SizedBox(height: 12.h),
      itemBuilder: (context, idx) {
        final ride = ctrl.completedRides[idx];
        return _buildRideCard(context, ctrl, ride);
      },
    );
  }

  Widget _buildRideCard(
      BuildContext context, ActivityController ctrl, ActivityRideModel ride) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        ctrl.openRideDetails(context, ride);
      },
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: AppColors.warmBeige.withOpacity(0.85),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Service + Ride ID + Fare
            Row(
              children: [
                Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    color: AppColors.stone,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: const Center(
                    child: Icon(Iconsax.car,
                        size: 20, color: AppColors.deepForestGreen),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ride.serviceName,
                        style: TextStyle(
                                                    fontSize: 14.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.nearBlack,
                        ),
                      ),
                      Text(
                        'ID: ${ride.id} Â· ${ride.date}',
                        style: TextStyle(
                                                    fontSize: 11.5.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.softSlate,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  ride.fare,
                  style: TextStyle(
                                        fontSize: 17.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForestGreen,
                  ),
                ),
              ],
            ),

            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Divider(
                height: 1.h,
                color: AppColors.warmBeige.withOpacity(0.6),
              ),
            ),

            // Route Preview
            Row(
              children: [
                Container(width: 7.w, height: 7.w, decoration: const BoxDecoration(color: AppColors.freshGreen, shape: BoxShape.circle)),
                SizedBox(width: 8.w),
                Expanded(child: Text(ride.pickup, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle( fontSize: 12.sp, fontWeight: FontWeight.w500, color: AppColors.nearBlack))),
              ],
            ),
            SizedBox(height: 4.h),
            Row(
              children: [
                Container(width: 7.w, height: 7.w, decoration: BoxDecoration(color: AppColors.deepForestGreen, borderRadius: BorderRadius.circular(2.r))),
                SizedBox(width: 8.w),
                Expanded(child: Text(ride.drop, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle( fontSize: 12.sp, fontWeight: FontWeight.w500, color: AppColors.nearBlack))),
              ],
            ),

            SizedBox(height: 12.h),

            // Bottom Action Bar: Payment status & "Invoice â€º"
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Iconsax.card_tick,
                        size: 14.sp, color: AppColors.softSlate),
                    SizedBox(width: 5.w),
                    Text(
                      ride.paidVia,
                      style: TextStyle(
                                                fontSize: 11.5.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.softSlate,
                      ),
                    ),
                    if (ride.status == ActivityRideStatus.completed) ...[
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: ride.userRating != null
                              ? const Color(0xFFFEF3C7)
                              : const Color(0xFFEBF2ED),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          ride.userRating != null
                              ? 'â˜… ${ride.userRating!.toStringAsFixed(1)}'
                              : 'â˜… Rate',
                          style: TextStyle(
                                                        fontSize: 10.5.sp,
                            fontWeight: FontWeight.w800,
                            color: ride.userRating != null
                                ? const Color(0xFFB45309)
                                : AppColors.deepForestGreen,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                // Invoice button with right arrow
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.stone,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Invoice',
                        style: TextStyle(
                                                    fontSize: 11.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepForestGreen,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 15.sp,
                        color: AppColors.deepForestGreen,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    int? count,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isActive ? AppColors.softWhite : Colors.transparent,
            borderRadius: BorderRadius.circular(10.r),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                                            fontSize: 12.5.sp,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                      color: isActive ? AppColors.deepForestGreen : AppColors.softSlate,
                    ),
                  ),
                  if (count != null) ...[
                    SizedBox(width: 5.w),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.deepForestGreen : AppColors.warmBeige,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                                                    fontSize: 9.5.sp,
                          fontWeight: FontWeight.w800,
                          color: isActive ? Colors.white : AppColors.nearBlack,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
