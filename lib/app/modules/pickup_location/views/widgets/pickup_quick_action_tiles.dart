import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/pickup_location_controller.dart';

/// Quick actions for Pickup Location screen: Current GPS Location, Choose on Map & Saved Places.
/// 100% GetView pattern (< 500 lines).
class PickupQuickActionTiles extends GetView<PickupLocationController> {
  const PickupQuickActionTiles({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Quick Action 1: Use Current GPS Location
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          child: InkWell(
            onTap: () => controller.useCurrentGpsLocation(),
            borderRadius: BorderRadius.circular(16.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.warmBeige, width: 1.0),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40.r,
                    height: 40.r,
                    decoration: BoxDecoration(
                      color: AppColors.deepForestGreen.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.my_location_rounded,
                      color: AppColors.deepForestGreen,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Use current location',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.nearBlack,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Enable GPS for instant pinpoint pickup',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.softSlate,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.softSlate,
                    size: 20.sp,
                  ),
                ],
              ),
            ),
          ),
        ),

        SizedBox(height: 10.h),

        // Quick Action 2: Choose on Map
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          child: InkWell(
            onTap: () => controller.chooseOnMap(),
            borderRadius: BorderRadius.circular(16.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.warmBeige, width: 1.0),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40.r,
                    height: 40.r,
                    decoration: BoxDecoration(
                      color: AppColors.accentOrange.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Iconsax.map_1,
                      color: AppColors.accentOrange,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Choose location on map',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.nearBlack,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Drag the map pin to select exact spot',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.softSlate,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.softSlate,
                    size: 20.sp,
                  ),
                ],
              ),
            ),
          ),
        ),

        SizedBox(height: 18.h),

        // Saved Places Row (Home / Work)
        Text(
          'Saved Places',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 13.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.softSlate,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          children: controller.savedPlaces.map((place) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: place.id == 'saved_home' ? 8.w : 0),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  child: InkWell(
                    onTap: () => controller.selectPickup(place.subtitle),
                    borderRadius: BorderRadius.circular(14.r),
                    child: Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(color: AppColors.warmBeige, width: 1.0),
                      ),
                      child: Row(
                        children: [
                          Icon(place.icon, color: AppColors.deepForestGreen, size: 20.sp),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  place.title,
                                  style: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.nearBlack,
                                  ),
                                ),
                                Text(
                                  place.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 11.sp,
                                    color: AppColors.softSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
