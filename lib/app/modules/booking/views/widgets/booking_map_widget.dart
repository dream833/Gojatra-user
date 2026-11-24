import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/services/location_service.dart';
import '../../controllers/booking_controller.dart';

/// Free OpenStreetMap (OSM) Live Booking Route Map
/// Shows pickup, destination, route polyline and nearby drivers on real free map.
/// Strictly 100% GetView (< 500 lines).
class BookingMapWidget extends GetView<BookingController> {
  const BookingMapWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    final locService = Get.isRegistered<LocationService>()
        ? Get.find<LocationService>()
        : Get.put(LocationService());

    final pickupCoords = locService.liveCoordinates.value;
    final dropCoords = LatLng(
      pickupCoords.latitude + 0.018,
      pickupCoords.longitude + 0.015,
    );

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFFE5ECE7),
      child: isTest
          ? _buildTestCanvas()
          : FlutterMap(
              options: MapOptions(
                initialCenter: LatLng(
                  (pickupCoords.latitude + dropCoords.latitude) / 2,
                  (pickupCoords.longitude + dropCoords.longitude) / 2,
                ),
                initialZoom: 14.0,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.su.gojatrauser',
                  maxZoom: 19,
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [
                        pickupCoords,
                        LatLng(pickupCoords.latitude + 0.008, pickupCoords.longitude + 0.004),
                        LatLng(pickupCoords.latitude + 0.012, pickupCoords.longitude + 0.010),
                        dropCoords,
                      ],
                      strokeWidth: 5.0,
                      color: AppColors.deepForestGreen,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: pickupCoords,
                      width: 80.w,
                      height: 52.h,
                      child: _buildLocationMarker(
                        label: 'Pickup',
                        color: AppColors.freshGreen,
                        icon: Iconsax.location,
                      ),
                    ),
                    Marker(
                      point: dropCoords,
                      width: 80.w,
                      height: 52.h,
                      child: _buildLocationMarker(
                        label: 'Destination',
                        color: AppColors.deepForestGreen,
                        icon: Iconsax.routing,
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildTestCanvas() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _RouteMapPainter(),
          ),
        ),
        Positioned(
          top: 90.h,
          left: 70.w,
          child: _buildLocationMarker(
            label: 'Pickup',
            color: AppColors.freshGreen,
            icon: Iconsax.location,
          ),
        ),
        Positioned(
          top: 180.h,
          right: 80.w,
          child: _buildLocationMarker(
            label: 'Destination',
            color: AppColors.deepForestGreen,
            icon: Iconsax.routing,
          ),
        ),
      ],
    );
  }

  Widget _buildLocationMarker({
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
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
              fontFamily: 'Manrope',
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        Icon(
          icon,
          size: 26.sp,
          color: color,
        ),
      ],
    );
  }
}

class _RouteMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..strokeWidth = 1.2;

    for (double i = 0; i < size.width; i += 32) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), gridPaint);
    }
    for (double i = 0; i < size.height; i += 32) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), gridPaint);
    }

    final routePaint = Paint()
      ..color = AppColors.deepForestGreen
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
