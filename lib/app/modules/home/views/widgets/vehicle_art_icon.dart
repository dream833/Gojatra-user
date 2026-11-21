import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../controllers/home_controller.dart';

class VehicleArtIcon extends GetView<HomeController> {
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
    final double iconSize = size ?? 38.sp;

    switch (id) {
      case 'bike':
        return CustomPaint(
          size: Size(iconSize * 1.5, iconSize),
          painter: _BikePainter(color: color),
        );
      case 'auto':
        return CustomPaint(
          size: Size(iconSize * 1.4, iconSize),
          painter: _AutoPainter(color: color),
        );
      case 'mini':
        return CustomPaint(
          size: Size(iconSize * 1.6, iconSize * 0.9),
          painter: _HatchbackPainter(color: color),
        );
      case 'prime_sedan':
        return CustomPaint(
          size: Size(iconSize * 1.8, iconSize * 0.85),
          painter: _SedanPainter(color: color),
        );
      default:
        return Icon(Iconsax.car, color: color, size: iconSize);
    }
  }
}

// Minimalist vector line art matching the concept image
class _BikePainter extends CustomPainter {
  final Color color;
  _BikePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Wheels
    final wheelRadius = h * 0.26;
    canvas.drawCircle(Offset(w * 0.22, h * 0.72), wheelRadius, paint);
    canvas.drawCircle(Offset(w * 0.78, h * 0.72), wheelRadius, paint);

    // Frame
    final path = Path();
    path.moveTo(w * 0.22, h * 0.72); // Rear hub
    path.lineTo(w * 0.44, h * 0.45); // Seat
    path.lineTo(w * 0.65, h * 0.45); // Tank
    path.lineTo(w * 0.78, h * 0.72); // Front hub
    path.lineTo(w * 0.68, h * 0.28); // Handlebar top
    path.lineTo(w * 0.62, h * 0.28); // Grip

    path.moveTo(w * 0.44, h * 0.45);
    path.lineTo(w * 0.52, h * 0.72); // Bottom bracket
    path.lineTo(w * 0.22, h * 0.72);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BikePainter oldDelegate) => oldDelegate.color != color;
}

class _AutoPainter extends CustomPainter {
  final Color color;
  _AutoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Wheels
    final wheelRadius = h * 0.22;
    canvas.drawCircle(Offset(w * 0.26, h * 0.76), wheelRadius, paint);
    canvas.drawCircle(Offset(w * 0.76, h * 0.76), wheelRadius, paint);

    // Body
    final path = Path();
    path.moveTo(w * 0.12, h * 0.74);
    path.lineTo(w * 0.12, h * 0.28); // Back
    path.quadraticBezierTo(w * 0.12, h * 0.18, w * 0.26, h * 0.18); // Top back curve
    path.lineTo(w * 0.74, h * 0.18); // Roof
    path.quadraticBezierTo(w * 0.88, h * 0.18, w * 0.88, h * 0.38); // Windshield top
    path.lineTo(w * 0.88, h * 0.68); // Front hood
    path.lineTo(w * 0.76, h * 0.68);

    // Cabin window divider
    path.moveTo(w * 0.22, h * 0.30);
    path.lineTo(w * 0.48, h * 0.30);
    path.lineTo(w * 0.48, h * 0.58);
    path.lineTo(w * 0.22, h * 0.58);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _AutoPainter oldDelegate) => oldDelegate.color != color;
}

class _HatchbackPainter extends CustomPainter {
  final Color color;
  _HatchbackPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Wheels
    final wheelRadius = h * 0.25;
    canvas.drawCircle(Offset(w * 0.24, h * 0.75), wheelRadius, paint);
    canvas.drawCircle(Offset(w * 0.76, h * 0.75), wheelRadius, paint);

    // Body
    final path = Path();
    path.moveTo(w * 0.08, h * 0.68);
    path.lineTo(w * 0.14, h * 0.42); // Hatch slope
    path.quadraticBezierTo(w * 0.20, h * 0.22, w * 0.38, h * 0.22); // Roof start
    path.lineTo(w * 0.65, h * 0.22); // Roof
    path.lineTo(w * 0.82, h * 0.44); // Windshield
    path.lineTo(w * 0.94, h * 0.50); // Hood
    path.quadraticBezierTo(w * 0.98, h * 0.54, w * 0.96, h * 0.68); // Front bumper

    // Windows
    path.moveTo(w * 0.32, h * 0.30);
    path.lineTo(w * 0.48, h * 0.30);
    path.lineTo(w * 0.48, h * 0.48);
    path.lineTo(w * 0.24, h * 0.48);
    path.close();

    path.moveTo(w * 0.52, h * 0.30);
    path.lineTo(w * 0.68, h * 0.30);
    path.lineTo(w * 0.78, h * 0.48);
    path.lineTo(w * 0.52, h * 0.48);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HatchbackPainter oldDelegate) => oldDelegate.color != color;
}

class _SedanPainter extends CustomPainter {
  final Color color;
  _SedanPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Wheels
    final wheelRadius = h * 0.24;
    canvas.drawCircle(Offset(w * 0.22, h * 0.76), wheelRadius, paint);
    canvas.drawCircle(Offset(w * 0.78, h * 0.76), wheelRadius, paint);

    // Sedan Profile
    final path = Path();
    path.moveTo(w * 0.04, h * 0.68);
    path.lineTo(w * 0.16, h * 0.52); // Trunk
    path.lineTo(w * 0.30, h * 0.26); // Rear windshield
    path.lineTo(w * 0.68, h * 0.26); // Roof
    path.lineTo(w * 0.82, h * 0.50); // Front windshield
    path.lineTo(w * 0.96, h * 0.56); // Long hood
    path.quadraticBezierTo(w * 0.99, h * 0.62, w * 0.96, h * 0.72); // Front bumper

    // Windows
    path.moveTo(w * 0.32, h * 0.33);
    path.lineTo(w * 0.47, h * 0.33);
    path.lineTo(w * 0.47, h * 0.48);
    path.lineTo(w * 0.24, h * 0.48);
    path.close();

    path.moveTo(w * 0.51, h * 0.33);
    path.lineTo(w * 0.66, h * 0.33);
    path.lineTo(w * 0.76, h * 0.48);
    path.lineTo(w * 0.51, h * 0.48);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SedanPainter oldDelegate) => oldDelegate.color != color;
}
