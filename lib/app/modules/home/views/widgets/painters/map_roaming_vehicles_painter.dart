import 'package:flutter/material.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';

/// Custom Painter for Realistic Animated Roaming Vehicles on Map Roads
/// Dynamically tracks curved paths with tangential heading rotation:
/// - Deep Forest Green Sedan (Prime Cab) on Primary Highway
/// - Agile Solo Scooter / Bike on Northwest Diagonal
/// - Go Mini Hatchback on North-South Avenue
/// - Traditional Auto-Rickshaw (Yellow & Green canopy) on Southern Crossway
/// - Fast Commuter Bike on Northern Cross Street
class MapRoamingVehiclesPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0

  const MapRoamingVehiclesPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Road 1: Primary diagonal highway across city
    final highway = Path()
      ..moveTo(-20, h * 0.40)
      ..cubicTo(w * 0.35, h * 0.48, w * 0.65, h * 0.38, w + 20, h * 0.55);

    // Road 2: Major North-South avenue
    final avenue = Path()
      ..moveTo(w * 0.46, -20)
      ..cubicTo(w * 0.48, h * 0.40, w * 0.44, h * 0.70, w * 0.50, h + 20);

    // Road 3: Northwest diagonal street
    final street1 = Path()
      ..moveTo(w * 0.15, -20)
      ..lineTo(w * 0.28, h + 20);

    // Road 4: Southern cross highway
    final street4 = Path()
      ..moveTo(-20, h * 0.75)
      ..cubicTo(w * 0.40, h * 0.72, w * 0.70, h * 0.85, w + 20, h * 0.80);

    // Road 5: Northern cross street (reverse direction)
    final street3 = Path()
      ..moveTo(w + 20, h * 0.22)
      ..lineTo(-20, h * 0.18);

    // 1. Vehicle 1: Deep Forest Green Sedan (Prime Cab) on Main Highway
    _drawVehicleOnPath(
      canvas: canvas,
      path: highway,
      fraction: (progress * 0.95 + 0.1) % 1.0,
      drawVehicle: (c) => _drawTopDownCar(c, bodyColor: AppColors.deepForestGreen),
    );

    // 2. Vehicle 2: Agile Solo Bike / Scooter on Street 1
    _drawVehicleOnPath(
      canvas: canvas,
      path: street1,
      fraction: (progress * 1.4 + 0.4) % 1.0,
      drawVehicle: (c) => _drawTopDownScooter(c, color: AppColors.deepForestGreen),
    );

    // 3. Vehicle 3: Sleek Hatchback (Go Mini) on Avenue
    _drawVehicleOnPath(
      canvas: canvas,
      path: avenue,
      fraction: (progress * 0.85 + 0.65) % 1.0,
      drawVehicle: (c) => _drawTopDownCar(c, bodyColor: const Color(0xFF2E7D32), isMini: true),
    );

    // 4. Vehicle 4: Traditional Green & Yellow Auto-Rickshaw on Street 4
    _drawVehicleOnPath(
      canvas: canvas,
      path: street4,
      fraction: (progress * 1.05 + 0.2) % 1.0,
      drawVehicle: (c) => _drawTopDownAuto(c),
    );

    // 5. Vehicle 5: Fast Delivery Bike on Northern Cross Street
    _drawVehicleOnPath(
      canvas: canvas,
      path: street3,
      fraction: (progress * 1.35 + 0.75) % 1.0,
      drawVehicle: (c) => _drawTopDownScooter(c, color: const Color(0xFF10251A)),
    );
  }

  void _drawVehicleOnPath({
    required Canvas canvas,
    required Path path,
    required double fraction,
    required void Function(Canvas) drawVehicle,
  }) {
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final distance = (fraction * metric.length) % metric.length;
    final tangent = metric.getTangentForOffset(distance);
    if (tangent == null) return;

    canvas.save();
    canvas.translate(tangent.position.dx, tangent.position.dy);
    canvas.rotate(tangent.angle);
    drawVehicle(canvas);
    canvas.restore();
  }

  // --- Top-Down Car Silhouette ---
  void _drawTopDownCar(Canvas canvas, {required Color bodyColor, bool isMini = false}) {
    final length = isMini ? 13.0 : 15.0;
    final width = isMini ? 6.8 : 7.6;

    // Ambient drop shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0.4, 1.2), width: length, height: width),
        const Radius.circular(2.5),
      ),
      Paint()..color = Colors.black.withOpacity(0.12),
    );

    // Car Body Chassis
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: length, height: width),
        const Radius.circular(2.5),
      ),
      Paint()..color = bodyColor,
    );

    // Windshields (Front: +X direction, Rear: -X direction)
    final glassPaint = Paint()..color = const Color(0xFF10251A);
    // Front windshield
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(length * 0.08, -width * 0.35, length * 0.22, width * 0.7),
        const Radius.circular(1.0),
      ),
      glassPaint,
    );
    // Rear windshield
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-length * 0.32, -width * 0.35, length * 0.16, width * 0.7),
        const Radius.circular(1.0),
      ),
      glassPaint,
    );

    // Headlight glow points
    final headlightPaint = Paint()..color = const Color(0xFFFFFAED);
    canvas.drawCircle(Offset(length * 0.5, -width * 0.30), 0.7, headlightPaint);
    canvas.drawCircle(Offset(length * 0.5, width * 0.30), 0.7, headlightPaint);
  }

  // --- Top-Down Scooter Silhouette ---
  void _drawTopDownScooter(Canvas canvas, {required Color color}) {
    // Ambient shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0.3, 0.8), width: 11.5, height: 4.6),
        const Radius.circular(2.0),
      ),
      Paint()..color = Colors.black.withOpacity(0.12),
    );

    // Scooter Body Spine
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(-4.5, 0), const Offset(4.5, 0), stroke);

    // Handlebar at front (+X direction)
    canvas.drawLine(const Offset(3.0, -2.2), const Offset(3.0, 2.2), stroke..strokeWidth = 1.5);

    // Rider Helmet Dot
    canvas.drawCircle(const Offset(-0.4, 0), 2.2, Paint()..color = color..style = PaintingStyle.fill);
    // Visor highlight facing front
    canvas.drawCircle(const Offset(1.1, 0), 0.9, Paint()..color = Colors.white..style = PaintingStyle.fill);
  }

  // --- Top-Down Auto-Rickshaw Silhouette ---
  void _drawTopDownAuto(Canvas canvas) {
    // Ambient shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0.4, 1.0), width: 12.0, height: 7.2),
        const Radius.circular(2.2),
      ),
      Paint()..color = Colors.black.withOpacity(0.12),
    );

    // Tapered auto body (tapered front nose +X, wider passenger cabin -X)
    final autoPath = Path()
      ..moveTo(5.5, -1.8)
      ..lineTo(-5.0, -3.4)
      ..lineTo(-5.0, 3.4)
      ..lineTo(5.5, 1.8)
      ..close();

    canvas.drawPath(
      autoPath,
      Paint()..color = const Color(0xFF075B30)..style = PaintingStyle.fill,
    );

    // Yellow Canopy Roof
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(-1.2, 0), width: 7.2, height: 5.6),
        const Radius.circular(1.5),
      ),
      Paint()..color = const Color(0xFFEAD188)..style = PaintingStyle.fill,
    );

    // Windshield bar
    canvas.drawLine(
      const Offset(3.2, -1.8),
      const Offset(3.2, 1.8),
      Paint()..color = const Color(0xFF10251A)..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant MapRoamingVehiclesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
