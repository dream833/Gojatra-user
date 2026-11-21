import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../data/config/appcolor.dart';
import '../../controllers/booking_controller.dart';

/// Top Map Simulation with Stylized Road Route & Nearby Vehicle Markers
class BookingMapWidget extends GetView<BookingController> {
  const BookingMapWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 380.h,
      decoration: BoxDecoration(
        color: const Color(0xFFE5ECE7),
        border: Border(
          bottom: BorderSide(
            color: AppColors.border,
            width: 1.w,
          ),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Stylized Road Lines
          CustomPaint(
            size: Size(double.infinity, 380.h),
            painter: _RouteMapPainter(),
          ),

          // Pickup Pin
          Positioned(
            top: 90.h,
            left: 70.w,
            child: _buildLocationMarker(
              label: 'Pickup',
              color: AppColors.primary,
              icon: Iconsax.location,
            ),
          ),

          // Dropoff Pin
          Positioned(
            top: 180.h,
            right: 80.w,
            child: _buildLocationMarker(
              label: 'Destination',
              color: AppColors.accent,
              icon: Iconsax.routing,
            ),
          ),

          // Nearby Vehicles Simulation
          Positioned(
            top: 130.h,
            left: 140.w,
            child: _buildVehicleMarker(Iconsax.routing, AppColors.primary),
          ),
          Positioned(
            top: 160.h,
            left: 200.w,
            child: _buildVehicleMarker(Iconsax.car, AppColors.accentOrange),
          ),
          Positioned(
            top: 100.h,
            right: 130.w,
            child: _buildVehicleMarker(Iconsax.car, const Color(0xFF2563EB)),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationMarker({
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Column(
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
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        Icon(
          icon,
          size: 34.sp,
          color: color,
        ),
      ],
    );
  }

  Widget _buildVehicleMarker(IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(6.r),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        icon,
        size: 16.sp,
        color: color,
      ),
    );
  }
}

class _RouteMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Background Grid
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..strokeWidth = 1.2;

    for (double i = 0; i < size.width; i += 32) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), gridPaint);
    }
    for (double i = 0; i < size.height; i += 32) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), gridPaint);
    }

    // Stylized Road Route
    final routePaint = Paint()
      ..color = AppColors.primary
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
