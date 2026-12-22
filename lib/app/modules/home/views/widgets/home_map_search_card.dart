import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/app_config.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/services/location_service.dart';
import 'package:gojtrauser/app/routes/app_pages.dart';

import '../../controllers/home_controller.dart';
import 'home_map_pin_picker_sheet.dart';
import 'live_map_preview_widget.dart';

/// Full-width expansive Map & Ola-style Round Green Corner Search Section.
/// Strictly 100% GetView (< 500 lines).
class HomeMapSearchCard extends GetView<HomeController> {
  const HomeMapSearchCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 1. Expansive Live Map with Floating Controls
        _buildExpansiveMap(context),

        SizedBox(height: 12.h),

        // 2. Round Green Corner "Where are you going?" Search Bar (Ola Style)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              _buildRoundGreenSearchBar(context),

              // 3. Quick Destination Recommendations Card (Only from completed rides)
              _buildQuickDestinationsCard(context),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openMapLocationPicker(BuildContext context) async {
    HapticFeedback.lightImpact();
    final res = await HomeMapPinPickerSheet.show(
      context,
      isPickup: true,
      initialLocation: controller.pickupLocation.value,
    );
    if (res != null && res.isNotEmpty) {
      controller.pickupLocation.value = res;
      AppConfig.showSuccess(
        title: 'Location Fetched from Map',
        message: 'Pickup location set to $res',
      );
    }
  }

  // ===========================================================================
  // 1. EXPANSIVE FULL-WIDTH LIVE MAP
  // ===========================================================================
  Widget _buildExpansiveMap(BuildContext context) {
    final locationService = Get.isRegistered<LocationService>()
        ? Get.find<LocationService>()
        : Get.put(LocationService());

    return SizedBox(
      height: 280.h,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24.r)),
        child: Stack(
          children: [
            // Background Full-Width Live Vector Map with Roaming Vehicles (Edge-to-Edge like Ola)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _openMapLocationPicker(context),
                child: const LiveMapPreviewWidget(
                  height: double.infinity,
                  isFullScreen: true,
                ),
              ),
            ),

            // Floating Active Pickup Location Pill on Top Right (Tapping goes to PickupLocationView)
            Positioned(
              top: 14.h,
              right: 14.w,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
                elevation: 3,
                shadowColor: Colors.black.withOpacity(0.18),
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Get.toNamed(Routes.PICKUP_LOCATION);
                  },
                  borderRadius: BorderRadius.circular(24.r),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 8.h,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8.r,
                          height: 8.r,
                          decoration: const BoxDecoration(
                            color: Color(0xFF159447),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 165.w),
                          child: Obx(
                            () => Text(
                              controller.pickupLocation.value,
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.nearBlack,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Icon(
                          Icons.favorite_border_rounded,
                          size: 16.sp,
                          color: AppColors.softSlate,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Floating Locate Current Position (GPS Crosshair) Button
            Positioned(
              right: 14.w,
              bottom: 60.h,
              child: Material(
                color: Colors.white,
                shape: const CircleBorder(),
                elevation: 4,
                shadowColor: Colors.black.withOpacity(0.18),
                child: InkWell(
                  onTap: () => controller.locateCurrentPosition(),
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: EdgeInsets.all(11.r),
                    child: Icon(
                      Icons.my_location_rounded,
                      size: 20.sp,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                ),
              ),
            ),

            // Floating "Fetch on map" Pill on Bottom-Left
            Positioned(
              left: 14.w,
              bottom: 60.h,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
                elevation: 4,
                shadowColor: Colors.black.withOpacity(0.18),
                child: InkWell(
                  onTap: () => _openMapLocationPicker(context),
                  borderRadius: BorderRadius.circular(20.r),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 7.h,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Iconsax.map,
                          size: 15.sp,
                          color: AppColors.deepForestGreen,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'Fetch on map',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepForestGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Floating Location GPS Disabled Warning Banner (Ola Style)
            Obx(() {
              if (locationService.isLocationServiceEnabled.value) {
                return const SizedBox.shrink();
              }

              return Positioned(
                left: 12.w,
                right: 12.w,
                bottom: 8.h,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFF171A18,
                    ), // Dark pill as in Ola screenshot
                    borderRadius: BorderRadius.circular(24.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.24),
                        blurRadius: 10.r,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Confirm your location or turn on your phone GPS for accurate pickup',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            height: 1.25,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      ElevatedButton(
                        onPressed: () => locationService.promptEnableLocation(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.nearBlack,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          minimumSize: Size(65.w, 32.h),
                        ),
                        child: Text(
                          'Turn On',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.nearBlack,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. UBER-STYLE CLEAN SEARCH PILL ("Where to?" + "Now")
  // ===========================================================================
  Widget _buildRoundGreenSearchBar(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          Get.toNamed(Routes.PLAN_RIDE);
        },
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10.r,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Iconsax.search_normal_1,
                size: 18.sp,
                color: AppColors.nearBlack,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  'Where to?',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nearBlack,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Iconsax.clock,
                      size: 13.sp,
                      color: AppColors.nearBlack,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Now',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.nearBlack,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 14.sp,
                      color: AppColors.nearBlack,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 3. QUICK DESTINATIONS CARD (Only from completed rides)
  // ===========================================================================
  Widget _buildQuickDestinationsCard(BuildContext context) {
    return Obx(() {
      final items = controller.completedDestinations;
      if (items.isEmpty) {
        return const SizedBox.shrink();
      }

      return Container(
        margin: EdgeInsets.only(top: 10.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.warmBeige, width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10.r,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: List.generate(items.length, (index) {
            final item = items[index];
            final address = (item['address'] ?? '').toString();
            final lat = double.tryParse('${item['lat']}');
            final lng = double.tryParse('${item['lng']}');
            return Column(
              children: [
                _buildDestinationItem(
                  title: address,
                  onTap: () {
                    if (lat != null && lng != null) {
                      controller.destinationLat.value = lat;
                      controller.destinationLng.value = lng;
                    }
                    controller.selectDestinationAndBook(address);
                  },
                ),
                if (index < items.length - 1)
                  Divider(
                    height: 1,
                    thickness: 0.8,
                    indent: 50.w,
                    color: AppColors.warmBeige.withOpacity(0.7),
                  ),
              ],
            );
          }),
        ),
      );
    });
  }

  Widget _buildDestinationItem({
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
          child: Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 20.sp,
                color: AppColors.nearBlack,
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.nearBlack,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20.sp,
                color: AppColors.nearBlack,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
