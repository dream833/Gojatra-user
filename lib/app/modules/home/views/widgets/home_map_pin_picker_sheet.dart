import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/services/location_service.dart';
import '../../controllers/home_controller.dart';
import 'live_map_preview_widget.dart';

/// Interactive Map Pin Picker Sheet:
/// Allows the user to visually position and pin their Pickup or Drop location on the map.
class HomeMapPinPickerSheet extends GetView {
  final bool isPickup;
  final String initialLocation;

  const HomeMapPinPickerSheet({
    super.key,
    required this.isPickup,
    required this.initialLocation,
  });

  static Future<String?> show(
    BuildContext context, {
    required bool isPickup,
    required String initialLocation,
  }) {
    return Get.bottomSheet<String>(
      HomeMapPinPickerSheet(
        isPickup: isPickup,
        initialLocation: initialLocation,
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedLocation = (initialLocation.isNotEmpty
            ? initialLocation
            : (isPickup ? 'Salt Lake, Kolkata' : 'Park Street, Kolkata'))
        .obs;

    final landmarks = [
      'Salt Lake Sector V, Kolkata',
      'Park Street, Kolkata',
      'Howrah Railway Station',
      'Airport Terminal 2, Kolkata',
      'Victoria Memorial, Maidan',
      'New Town City Center 2',
      'Esplanade Metro Station',
    ];

    final themeColor =
        isPickup ? AppColors.freshGreen : AppColors.deepForestGreen;

    return Container(
      height: 0.88.sh,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: EdgeInsets.only(top: 10.h, bottom: 6.h),
            width: 42.w,
            height: 4.5.h,
            decoration: BoxDecoration(
              color: AppColors.warmBeige,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),

          // Top Header Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    width: 38.w,
                    height: 38.w,
                    decoration: const BoxDecoration(
                      color: AppColors.softWhite,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.close_rounded,
                        color: AppColors.nearBlack,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                Text(
                  isPickup ? 'Pin Pickup Location' : 'Pin Drop Location',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 16.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nearBlack,
                  ),
                ),
                SizedBox(width: 38.w), // Balance spacing
              ],
            ),
          ),

          // Horizontal Landmark Chips
          SizedBox(
            height: 38.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: landmarks.length,
              separatorBuilder: (context, index) => SizedBox(width: 8.w),
              itemBuilder: (context, index) {
                final item = landmarks[index];
                return Obx(() {
                  final isSelected = selectedLocation.value == item;
                  return GestureDetector(
                    onTap: () => selectedLocation.value = item,
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? themeColor
                            : AppColors.softWhite,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: isSelected ? themeColor : AppColors.warmBeige,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.location,
                            size: 13.sp,
                            color: isSelected
                                ? Colors.white
                                : AppColors.deepForestGreen,
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            item.split(',').first,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.nearBlack,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                });
              },
            ),
          ),

          SizedBox(height: 10.h),

          // Interactive Map Area with Centered Pin
          Expanded(
            child: ClipRRect(
              child: Stack(
                children: [
                  // Free OpenStreetMap Interactive Canvas
                  Positioned.fill(
                    child: LiveMapPreviewWidget(
                      interactive: true,
                      showCenterPin: false,
                      onPositionChanged: (coords) async {
                        final loc = Get.isRegistered<LocationService>()
                            ? Get.find<LocationService>()
                            : Get.put(LocationService());
                        final addr = await loc.reverseGeocode(
                          coords.latitude,
                          coords.longitude,
                        );
                        selectedLocation.value = addr;
                      },
                    ),
                  ),

                  // Center Location Pin
                  Center(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 30.h),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: AppColors.nearBlack,
                              borderRadius: BorderRadius.circular(12.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              isPickup ? 'Pickup here' : 'Drop here',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 10.5.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Icon(
                            Icons.location_on_rounded,
                            size: 42.sp,
                            color: themeColor,
                          ),
                          // Pin shadow on ground
                          Container(
                            width: 12.w,
                            height: 4.h,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Right-side Floating "Current Location" Button
                  Positioned(
                    right: 16.w,
                    bottom: 48.h,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () async {
                          HapticFeedback.lightImpact();
                          final loc = Get.isRegistered<LocationService>()
                              ? Get.find<LocationService>()
                              : Get.put(LocationService());
                          final pos = await loc.fetchOriginalLocation();
                          if (pos != null && loc.liveAddress.value.isNotEmpty) {
                            selectedLocation.value = loc.liveAddress.value;
                          } else {
                            final homeController =
                                Get.isRegistered<HomeController>()
                                    ? Get.find<HomeController>()
                                    : null;
                            selectedLocation.value =
                                homeController?.pickupLocation.value ??
                                    'Salt Lake Sector 1, Kolkata';
                          }
                        },
                        borderRadius: BorderRadius.circular(24.r),
                        child: Container(
                          width: 44.w,
                          height: 44.w,
                          decoration: BoxDecoration(
                            color: AppColors.softWhite,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.warmBeige.withOpacity(0.9),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.12),
                                blurRadius: 10.r,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              Icons.my_location_rounded,
                              size: 22.sp,
                              color: themeColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Helpful instruction pill
                  Positioned(
                    bottom: 12.h,
                    left: 20.w,
                    right: 20.w,
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 14.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: AppColors.softWhite.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Text(
                          'Tap any landmark or drag to reposition pin',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.softSlate,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Confirmation Card
          Container(
            padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 20.h),
            decoration: BoxDecoration(
              color: AppColors.softWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: BoxDecoration(
                        color: themeColor.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Iconsax.location5,
                          size: 16.sp,
                          color: themeColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isPickup ? 'PICKUP ADDRESS' : 'DROP ADDRESS',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.softSlate,
                              letterSpacing: 0.5,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Obx(() => Text(
                                selectedLocation.value,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.nearBlack,
                                ),
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                ElevatedButton(
                  onPressed: () => Get.back(result: selectedLocation.value),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForestGreen,
                    minimumSize: Size(double.infinity, 50.h),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  child: Text(
                    'Confirm Pin Location',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
