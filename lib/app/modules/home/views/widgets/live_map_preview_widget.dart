import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/services/location_service.dart';
import '../../controllers/home_controller.dart';
import 'painters/map_roaming_vehicles_painter.dart';
import 'painters/subtle_city_map_painter.dart';

/// Interactive Google Maps Live Map Widget
/// Displays live user location, roaming vehicles overlay, and fallback painter in tests.
/// Strictly 100% GetView (< 500 lines).
class LiveMapPreviewWidget extends GetView<HomeController> {
  final double? height;
  final bool isFullScreen;
  final bool interactive;
  final LatLng? center;
  final ValueChanged<LatLng>? onPositionChanged;
  final ValueChanged<GoogleMapController>? onMapCreated;
  final bool showCenterPin;

  const LiveMapPreviewWidget({
    super.key,
    this.height,
    this.isFullScreen = false,
    this.interactive = false,
    this.center,
    this.onPositionChanged,
    this.onMapCreated,
    this.showCenterPin = true,
  });

  @override
  Widget build(BuildContext context) {
    final locationService = Get.isRegistered<LocationService>()
        ? Get.find<LocationService>()
        : Get.put(LocationService());

    final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');

    return Container(
      width: double.infinity,
      height: height ?? (isFullScreen ? double.infinity : 170.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EFEA),
        borderRadius: isFullScreen ? BorderRadius.zero : BorderRadius.circular(24.r),
        border: isFullScreen ? null : Border.all(color: AppColors.warmBeige, width: 1.0),
        boxShadow: isFullScreen
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 16.r,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: isFullScreen ? BorderRadius.zero : BorderRadius.circular(23.r),
        child: Stack(
          children: [
            // 1. Live Google Map (or vector painter in test mode)
            Positioned.fill(
              child: isTest
                  ? const CustomPaint(painter: SubtleCityMapPainter())
                  : Obx(() {
                      final targetCenter = center ?? locationService.liveCoordinates.value;
                      return Stack(
                        children: [
                          GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: targetCenter,
                              zoom: 15.2,
                            ),
                            onMapCreated: onMapCreated,
                            myLocationEnabled: true,
                            myLocationButtonEnabled: false,
                            zoomControlsEnabled: false,
                            mapToolbarEnabled: false,
                            compassEnabled: false,
                            scrollGesturesEnabled: interactive,
                            zoomGesturesEnabled: interactive,
                            tiltGesturesEnabled: false,
                            rotateGesturesEnabled: false,
                            onCameraMove: (position) {
                              if (interactive && onPositionChanged != null) {
                                onPositionChanged!(position.target);
                              }
                            },
                            markers: showCenterPin
                                ? {
                                    Marker(
                                      markerId: const MarkerId('user_location'),
                                      position: targetCenter,
                                      icon: BitmapDescriptor.defaultMarkerWithHue(
                                        BitmapDescriptor.hueGreen,
                                      ),
                                    ),
                                  }
                                : const {},
                          ),
                          // Roaming vehicles overlay
                          IgnorePointer(
                            child: AnimatedBuilder(
                              animation: controller.mapVehiclesAnim,
                              builder: (context, _) {
                                return CustomPaint(
                                  size: Size.infinite,
                                  painter: MapRoamingVehiclesPainter(
                                    progress: controller.mapVehiclesAnim.value,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    }),
            ),

            // 2. Center Location Pin fallback in test mode
            if (isTest && showCenterPin)
              Center(
                child: _buildUserLocationPin(),
              ),

            // 3. Floating Location Callout Pill
            Obx(() {
              if (!controller.showCurrentLocationCallout.value) {
                return const SizedBox.shrink();
              }
              return Positioned(
                top: 24.h,
                left: 16.w,
                right: 16.w,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: AppColors.nearBlack.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.20),
                          blurRadius: 10.r,
                          offset: const Offset(0, 3),
                        ),
                      ],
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
                        Flexible(
                          child: Text(
                            'Original Location: ${controller.pickupLocation.value}',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildUserLocationPin() {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 32.w,
            height: 32.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.freshGreen.withOpacity(0.18),
            ),
          ),
          Container(
            width: 14.w,
            height: 14.w,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 3,
                  offset: Offset(0, 1.5),
                ),
              ],
            ),
          ),
          Container(
            width: 8.w,
            height: 8.w,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.freshGreen,
            ),
          ),
        ],
      ),
    );
  }
}
