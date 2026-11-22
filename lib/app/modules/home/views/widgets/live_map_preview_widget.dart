import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/home_controller.dart';
import 'painters/map_roaming_vehicles_painter.dart';

/// Light, subtle vector city map preview showing user's live location
/// with realistic animated roaming vehicles (bikes, cars, auto-rickshaw):
/// - Soft ivory/cream city background (#F1EFEA)
/// - Low-contrast road grid (#E5E0D5) with pale centerlines
/// - Subtle pale green park areas (#E5EEDD) & mist blue water (#DCEAF0)
/// - Center user location: small green dot (#159447) with faint outer pulse
/// - Roaming vehicles moving realistically along curved roads with heading orientation
class LiveMapPreviewWidget extends GetView<HomeController> {
  final double? height;
  final bool isFullScreen;

  const LiveMapPreviewWidget({
    super.key,
    this.height,
    this.isFullScreen = false,
  });

  @override
  Widget build(BuildContext context) {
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
            // 1. Subtle Low-Contrast City Map Canvas
            const Positioned.fill(
              child: CustomPaint(
                painter: _SubtleCityMapPainter(),
              ),
            ),

            // 2. Realistic Roaming Vehicles (Bikes, Cabs, Auto cruising along roads)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: controller.mapVehiclesAnim,
                builder: (context, _) {
                  return CustomPaint(
                    painter: MapRoamingVehiclesPainter(
                      progress: controller.mapVehiclesAnim.value,
                    ),
                  );
                },
              ),
            ),

            // 3. User Live Location Pin (Small green dot with pulse)
            Center(
              child: _buildUserLocationPin(),
            ),

            // 4. Floating Location Callout Pill (Appears when location button is tapped)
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
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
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
                          width: 8.w,
                          height: 8.w,
                          decoration: const BoxDecoration(
                            color: AppColors.freshGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 7.w),
                        Flexible(
                          child: Text(
                            controller.pickupLocation.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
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
    return SizedBox(
      width: 40.w,
      height: 40.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Faint Outer Pulse Ring (12% opacity)
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.freshGreen.withOpacity(0.12),
            ),
          ),
          // Middle Semi-opaque Ring (25% opacity)
          Container(
            width: 22.w,
            height: 22.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.freshGreen.withOpacity(0.25),
            ),
          ),
          // Inner White Halo with Soft Shadow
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
          // Center Location Green Dot (#159447)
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

/// Custom Painter for Low-Contrast Light City Map
class _SubtleCityMapPainter extends CustomPainter {
  const _SubtleCityMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // --- 1. WATER BODIES (Mist Blue #DCEAF0) ---
    final waterPaint = Paint()
      ..color = const Color(0xFFDCEAF0)
      ..style = PaintingStyle.fill;

    // Lake on top right
    final lakePath = Path()
      ..moveTo(w * 0.78, 0)
      ..cubicTo(w * 0.82, h * 0.12, w * 0.94, h * 0.18, w, h * 0.20)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(lakePath, waterPaint);

    // Subtle pond on bottom left
    final pondPath = Path()
      ..moveTo(0, h * 0.70)
      ..cubicTo(w * 0.12, h * 0.72, w * 0.18, h * 0.88, 0, h * 0.96)
      ..close();
    canvas.drawPath(pondPath, waterPaint);

    // --- 2. PARKS & GREEN BELTS (Pale Sage #E5EEDD) ---
    final parkPaint = Paint()
      ..color = const Color(0xFFE5EEDD)
      ..style = PaintingStyle.fill;

    // Top left park
    final park1 = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.26, 0)
      ..cubicTo(w * 0.22, h * 0.16, w * 0.12, h * 0.22, 0, h * 0.24)
      ..close();
    canvas.drawPath(park1, parkPaint);

    // Mid-right park
    final park2 = Path()
      ..moveTo(w * 0.72, h * 0.65)
      ..cubicTo(w * 0.80, h * 0.60, w * 0.92, h * 0.68, w, h * 0.64)
      ..lineTo(w, h * 0.85)
      ..cubicTo(w * 0.88, h * 0.88, w * 0.76, h * 0.80, w * 0.72, h * 0.65)
      ..close();
    canvas.drawPath(park2, parkPaint);

    // --- 3. CITY ROAD GRID (Subtle Warm Grey #E5E0D5) ---
    final mainRoadPaint = Paint()
      ..color = const Color(0xFFE5E0D5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.0
      ..strokeCap = StrokeCap.round;

    final roadCenterline = Paint()
      ..color = const Color(0xFFFAF8F5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    final secondaryRoadPaint = Paint()
      ..color = const Color(0xFFEAE5DC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    // Primary diagonal highway
    final mainHighway = Path()
      ..moveTo(-10, h * 0.40)
      ..cubicTo(w * 0.35, h * 0.48, w * 0.65, h * 0.38, w + 10, h * 0.55);
    canvas.drawPath(mainHighway, mainRoadPaint);
    canvas.drawPath(mainHighway, roadCenterline);

    // Major vertical avenue
    final avenue = Path()
      ..moveTo(w * 0.46, -10)
      ..cubicTo(w * 0.48, h * 0.40, w * 0.44, h * 0.70, w * 0.50, h + 10);
    canvas.drawPath(avenue, mainRoadPaint);
    canvas.drawPath(avenue, roadCenterline);

    // Secondary connecting streets
    final street1 = Path()
      ..moveTo(w * 0.15, -10)
      ..lineTo(w * 0.28, h + 10);
    canvas.drawPath(street1, secondaryRoadPaint);

    final street2 = Path()
      ..moveTo(w * 0.75, -10)
      ..cubicTo(w * 0.72, h * 0.45, w * 0.70, h * 0.75, w * 0.68, h + 10);
    canvas.drawPath(street2, secondaryRoadPaint);

    final street3 = Path()
      ..moveTo(-10, h * 0.18)
      ..lineTo(w + 10, h * 0.22);
    canvas.drawPath(street3, secondaryRoadPaint);

    final street4 = Path()
      ..moveTo(-10, h * 0.75)
      ..cubicTo(w * 0.40, h * 0.72, w * 0.70, h * 0.85, w + 10, h * 0.80);
    canvas.drawPath(street4, secondaryRoadPaint);

    final street5 = Path()
      ..moveTo(w * 0.25, h * 0.45)
      ..lineTo(w * 0.55, h * 0.20);
    canvas.drawPath(street5, secondaryRoadPaint);

    // Subtle building blocks (pale stone #ECE8E0)
    final blockPaint = Paint()
      ..color = const Color(0xFFEBE6DC).withOpacity(0.5)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.28, h * 0.12, w * 0.14, h * 0.10),
        const Radius.circular(4),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.52, h * 0.55, w * 0.15, h * 0.12),
        const Radius.circular(4),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.10, h * 0.52, w * 0.12, h * 0.12),
        const Radius.circular(4),
      ),
      blockPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
