import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../activity/models/activity_ride_model.dart';

/// Controller for dedicated Trip Details & Invoice full-page view
class TripDetailsController extends GetxController {
  late final Rx<ActivityRideModel> ride;
  final isDownloading = false.obs;

  static const ActivityRideModel defaultRide = ActivityRideModel(
    id: '#GJ-84920',
    serviceName: 'Go Sedan',
    serviceId: 'sedan',
    date: 'Today, 21 Nov',
    time: '02:45 PM',
    fare: '₹249',
    pickup: 'Salt Lake Sector V, Kolkata',
    drop: 'Park Street, Kolkata',
    distance: '12.4 km',
    duration: '28 mins',
    paidVia: 'UPI (Google Pay)',
    driverName: 'Rajesh Kumar',
    driverVehicleNumber: 'WB 02 AK 4920',
    driverRating: 4.9,
    baseFare: '₹50',
    distanceFare: '₹175',
    taxes: '₹24',
    status: ActivityRideStatus.completed,
  );

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is ActivityRideModel) {
      ride = args.obs;
    } else if (args is Map && args['ride'] is ActivityRideModel) {
      ride = (args['ride'] as ActivityRideModel).obs;
    } else {
      ride = defaultRide.obs;
    }
  }

  String _pdfSafeMoney(String raw) => raw.replaceAll('₹', 'Rs. ').trim();

  Future<Uint8List> _buildInvoicePdf(ActivityRideModel r) async {
    final doc = pw.Document();
    final brandGreen = PdfColor.fromHex('#075B30');
    final softBg = PdfColor.fromHex('#F6F4EC');
    final borderClr = PdfColor.fromHex('#E2DCCB');

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.all(18),
              decoration: pw.BoxDecoration(
                color: brandGreen,
                borderRadius: pw.BorderRadius.circular(12),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'GO JATRA',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Official Ride Tax Invoice',
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        r.id,
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        '${r.date} • ${r.time}',
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 18),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: softBg,
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: borderClr),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'TRIP SUMMARY',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: brandGreen,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  _pdfRow('Service', r.serviceName),
                  _pdfRow('Captain', r.driverName),
                  if (r.driverVehicleNumber.isNotEmpty)
                    _pdfRow('Vehicle No.', r.driverVehicleNumber),
                  _pdfRow('Pickup', r.pickup),
                  _pdfRow('Dropoff', r.drop),
                  _pdfRow('Distance / Time', '${r.distance} • ${r.duration}'),
                  _pdfRow('Payment Mode', r.paidVia),
                ],
              ),
            ),
            pw.SizedBox(height: 18),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(color: borderClr),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'FARE BREAKDOWN',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: brandGreen,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  _pdfRow('Base Fare', _pdfSafeMoney(r.baseFare)),
                  _pdfRow('Distance Fare', _pdfSafeMoney(r.distanceFare)),
                  _pdfRow('Taxes & GST', _pdfSafeMoney(r.taxes)),
                  pw.Divider(color: borderClr),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Total Paid',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        _pdfSafeMoney(r.fare),
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: brandGreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.Spacer(),
            pw.Center(
              child: pw.Text(
                'Thank you for riding with Go Jatra! For help, contact care@gojatra.in',
                style: const pw.TextStyle(
                  fontSize: 9.5,
                  color: PdfColors.grey700,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return doc.save();
  }

  pw.Widget _pdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 10.5, color: PdfColors.grey700),
          ),
          pw.SizedBox(width: 12),
          pw.Expanded(
            child: pw.Text(
              value,
              textAlign: pw.TextAlign.right,
              style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<String> _savePdfLocally(Uint8List bytes, String fileName) async {
    try {
      if (Platform.isAndroid) {
        final dlDir = Directory('/storage/emulated/0/Download');
        if (await dlDir.exists()) {
          final file = File('${dlDir.path}/$fileName');
          await file.writeAsBytes(bytes, flush: true);
          return file.path;
        }
      }
    } catch (_) {
      // Fall back to app documents directory if scoped storage blocks /Download
    }
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  /// Download PDF invoice and open it directly inside the app
  Future<void> downloadInvoice() async {
    HapticFeedback.lightImpact();
    isDownloading.value = true;
    try {
      final current = ride.value;
      final cleanId = current.id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
      final fileName = 'GoJatra_Invoice_$cleanId.pdf';
      final pdfBytes = await _buildInvoicePdf(current);
      final savedPath = await _savePdfLocally(pdfBytes, fileName);

      isDownloading.value = false;

      Get.snackbar(
        'Invoice Downloaded',
        'Saved as $fileName',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.deepForestGreen,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );

      Get.dialog(
        Dialog.fullscreen(
          child: Scaffold(
            backgroundColor: AppColors.warmIvory,
            appBar: AppBar(
              backgroundColor: AppColors.deepForestGreen,
              foregroundColor: Colors.white,
              title: Text(
                'Invoice ${current.id}',
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              leading: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Get.back(),
              ),
            ),
            body: Column(
              children: [
                Container(
                  width: double.infinity,
                  color: const Color(0xFFEBF2ED),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Text(
                    'Saved: $savedPath',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 11.5,
                      color: AppColors.deepForestGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: PdfPreview(
                    build: (_) async => pdfBytes,
                    pdfFileName: fileName,
                    canChangePageFormat: false,
                    canChangeOrientation: false,
                    canDebug: false,
                    allowPrinting: true,
                    allowSharing: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      isDownloading.value = false;
      Get.snackbar(
        'Download Failed',
        'Could not generate PDF invoice: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
    }
  }

  /// Call driver
  void callDriver() {
    HapticFeedback.lightImpact();
    Get.snackbar(
      'Calling Driver',
      'Connecting to ${ride.value.driverName}...',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.deepForestGreen,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
    );
  }

  /// Share trip details
  void shareTrip() {
    HapticFeedback.lightImpact();
    Get.snackbar(
      'Trip Link Copied',
      'Shareable trip summary link copied to clipboard.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.deepForestGreen,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
    );
  }
}
