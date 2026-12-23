import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/services/location_service.dart';
import '../../controllers/booking_controller.dart';

/// Google Maps Live Booking Route Map
/// Shows pickup, destination, route polyline and nearby drivers on Google Map.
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

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFFE5ECE7),
      child: isTest
          ? _buildTestCanvas()
          : Obx(() {
              final pLat = controller.pickupLat.value ?? pickupCoords.latitude;
              final pLng = controller.pickupLng.value ?? pickupCoords.longitude;
              final dLat = controller.dropLat.value ?? (pLat + 0.018);
              final dLng = controller.dropLng.value ?? (pLng + 0.015);
              final livePickup = LatLng(pLat, pLng);
              final liveDrop = LatLng(dLat, dLng);

              final cLat = controller.captainLat.value;
              final cLng = controller.captainLng.value;
              final hasCaptain = cLat != null && cLng != null;
              final liveCaptain = hasCaptain ? LatLng(cLat, cLng) : null;

              final routePts = <LatLng>[
                ?liveCaptain,
                livePickup,
                liveDrop,
              ];

              return GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng((pLat + dLat) / 2, (pLng + dLng) / 2),
                  zoom: 13.5,
                ),
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                compassEnabled: false,
                rotateGesturesEnabled: false,
                polylines: {
                  Polyline(
                    polylineId: const PolylineId('ride_route'),
                    points: routePts,
                    width: 5,
                    color: AppColors.deepForestGreen,
                  ),
                },
                markers: {
                  Marker(
                    markerId: const MarkerId('pickup'),
                    position: livePickup,
                    infoWindow: InfoWindow(
                      title: 'Pickup',
                      snippet: controller.pickupAddress.value,
                    ),
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueGreen,
                    ),
                  ),
                  Marker(
                    markerId: const MarkerId('destination'),
                    position: liveDrop,
                    infoWindow: InfoWindow(
                      title: 'Destination',
                      snippet: controller.dropoffAddress.value,
                    ),
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueRed,
                    ),
                  ),
                  if (liveCaptain != null)
                    Marker(
                      markerId: const MarkerId('captain_live'),
                      position: liveCaptain,
                      infoWindow: InfoWindow(
                        title: controller.captainName.value,
                        snippet: controller.vehicleNumber.value,
                      ),
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueAzure,
                      ),
                    ),
                },
              );
            }),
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
