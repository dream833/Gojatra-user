import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/services/user_rides_service.dart';
import '../../../routes/app_pages.dart';
import '../../bottom_nav/controllers/bottom_nav_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../models/activity_ride_model.dart';

/// Controller for Activity Screen managing Active & Completed rides
class ActivityController extends GetxController {
  // 0: Active Rides, 1: Completed Rides
  final selectedTab = 0.obs;
  final isLoading = false.obs;

  // Active Rides List (populated live from /app/api/user/rides/list)
  final activeRides = <ActivityRideModel>[].obs;

  final completedRides = <ActivityRideModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchMyRides();
  }

  Future<void> fetchMyRides() async {
    if (!UserRidesService.instance.hasAuthToken) return;
    isLoading.value = true;
    try {
      final data = await UserRidesService.instance.fetchMyRides();
      if (data != null) {
        activeRides.assignAll(
          (data['active'] ?? []).map((e) => _mapRide(e, isActive: true)),
        );
        completedRides.assignAll(
          (data['completed'] ?? []).map((e) => _mapRide(e, isActive: false)),
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  ActivityRideModel _mapRide(Map<String, dynamic> raw, {required bool isActive}) {
    final numericId = int.tryParse('${raw['ride_id'] ?? 0}');
    final code = (raw['ride_code'] ?? '#GJ-${numericId ?? 0}').toString();
    final vType = (raw['vehicle_type'] ?? 'bike').toString();
    final statusStr = (raw['status'] ?? 'completed').toString().toLowerCase();
    final fareVal = double.tryParse('${raw['final_fare'] ?? raw['estimated_fare'] ?? 0}') ?? 0;
    final baseVal = double.tryParse('${raw['base_fare'] ?? 0}') ?? 0;
    final distFareVal = double.tryParse('${raw['distance_fare'] ?? 0}') ?? 0;
    final gstVal = double.tryParse('${raw['gst_amount'] ?? 0}') ?? 0;
    final distKm = double.tryParse('${raw['distance_km'] ?? 0}') ?? 0;
    final mins = int.tryParse('${raw['duration_minutes'] ?? 0}') ?? 0;
    final created = (raw['created_at'] ?? '').toString();

    return ActivityRideModel(
      numericRideId: numericId,
      id: code.startsWith('#') ? code : '#$code',
      rawStatus: statusStr,
      serviceName: vType
          .replaceAll('_', ' ')
          .split(' ')
          .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' '),
      serviceId: vType,
      date: created.length >= 10 ? created.substring(0, 10) : 'Today',
      time: created.length >= 16 ? created.substring(11, 16) : '',
      fare: '₹${fareVal.round()}',
      pickup: (raw['pickup_address'] ?? '').toString(),
      drop: (raw['drop_address'] ?? '').toString(),
      distance: '${distKm.toStringAsFixed(1)} km',
      duration: '$mins mins',
      paidVia: (raw['payment_mode'] ?? 'Cash').toString().toUpperCase(),
      driverName: (raw['driver_name'] ?? 'Assigning Captain').toString(),
      driverVehicleNumber: (raw['vehicle_number'] ?? '').toString(),
      driverRating: double.tryParse('${raw['driver_rating'] ?? 5.0}') ?? 5.0,
      userRating: raw['user_rating'] != null
          ? double.tryParse('${raw['user_rating']}')
          : null,
      userReview: raw['user_review']?.toString(),
      userReviewTags: raw['user_review_tags']?.toString(),
      baseFare: '₹${baseVal.round()}',
      distanceFare: '₹${distFareVal.round()}',
      taxes: '₹${gstVal.round()}',
      status: isActive
          ? ActivityRideStatus.active
          : statusStr == 'cancelled'
              ? ActivityRideStatus.cancelled
              : ActivityRideStatus.completed,
    );
  }

  void changeTab(int index) {
    selectedTab.value = index;
    fetchMyRides();
  }

  void bookNewRide() {
    // Switch to Home tab (0) and open journey planner
    if (Get.isRegistered<BottomNavController>()) {
      Get.find<BottomNavController>().changeTab(0);
    }
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().openDestinationSearch();
    }
  }

  void openRideDetails(BuildContext context, ActivityRideModel ride) {
    if (ride.status == ActivityRideStatus.active && ride.numericRideId != null) {
      Get.toNamed(
        Routes.BOOKING,
        arguments: {'resume_ride_id': ride.numericRideId},
      );
      return;
    }
    Get.toNamed(Routes.TRIP_DETAILS, arguments: ride);
  }
}
