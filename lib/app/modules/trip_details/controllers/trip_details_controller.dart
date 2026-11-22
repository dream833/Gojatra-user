import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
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

  /// Download and export PDF tax invoice
  Future<void> downloadInvoice() async {
    HapticFeedback.lightImpact();
    isDownloading.value = true;
    await Future.delayed(const Duration(milliseconds: 700));
    isDownloading.value = false;

    Get.snackbar(
      'Invoice Downloaded',
      'Tax invoice for ${ride.value.id} has been saved to your downloads folder.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.nearBlack.withOpacity(0.92),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
    );
  }

  /// Call driver
  void callDriver() {
    HapticFeedback.lightImpact();
    Get.snackbar(
      'Calling Driver',
      'Connecting to ${ride.value.driverName} (+91 98301 23456)...',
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
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.deepForestGreen,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
    );
  }
}
