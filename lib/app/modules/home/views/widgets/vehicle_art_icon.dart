import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'painters/vehicle_compact_painters.dart';
import 'painters/vehicle_sedan_suv_painters.dart';

/// Clean Vector Line Vehicle Illustration Icon
/// Dynamically selects specialized vector line painter by vehicle ID
class VehicleArtIcon extends GetView {
  final String id;
  final Color color;
  final double? size;

  const VehicleArtIcon({
    super.key,
    required this.id,
    required this.color,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final double iconSize = size ?? 36.sp;

    switch (id) {
      case 'bike':
        return CustomPaint(
          size: Size(iconSize * 1.55, iconSize * 0.95),
          painter: ScooterPainter(color: color),
        );
      case 'auto':
        return CustomPaint(
          size: Size(iconSize * 1.55, iconSize * 0.95),
          painter: AutoRickshawPainter(color: color),
        );
      case 'mini':
      case 'cab_mini':
        return CustomPaint(
          size: Size(iconSize * 1.6, iconSize * 0.9),
          painter: HatchbackPainter(color: color),
        );
      case 'ac':
        return CustomPaint(
          size: Size(iconSize * 1.6, iconSize * 0.9),
          painter: AcHatchbackPainter(color: color),
        );
      case 'sedan':
      case 'prime_sedan':
        return CustomPaint(
          size: Size(iconSize * 1.65, iconSize * 0.88),
          painter: SedanPainter(color: color),
        );
      case 'premium':
        return CustomPaint(
          size: Size(iconSize * 1.7, iconSize * 0.85),
          painter: PremiumSedanPainter(color: color),
        );
      case 'intercity':
        return CustomPaint(
          size: Size(iconSize * 1.65, iconSize * 0.92),
          painter: SuvPainter(color: color),
        );
      case 'parcel':
        return CustomPaint(
          size: Size(iconSize * 1.35, iconSize * 0.95),
          painter: ParcelPainter(color: color),
        );
      default:
        return CustomPaint(
          size: Size(iconSize * 1.6, iconSize * 0.88),
          painter: SedanPainter(color: color),
        );
    }
  }
}
