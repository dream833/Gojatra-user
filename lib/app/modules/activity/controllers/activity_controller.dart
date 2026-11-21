import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../bottom_nav/controllers/bottom_nav_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../models/activity_ride_model.dart';
import '../views/widgets/ride_invoice_details_sheet.dart';

/// Controller for Activity Screen managing Active & Completed rides
class ActivityController extends GetxController {
  // 0: Active Rides, 1: Completed Rides
  final selectedTab = 0.obs;

  // Active Rides List (empty by default to show "Now Book a ride")
  final activeRides = <ActivityRideModel>[].obs;

  // Completed Rides Sample Data
  final completedRides = <ActivityRideModel>[
    const ActivityRideModel(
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
      userRating: 5.0,
      baseFare: '₹50',
      distanceFare: '₹175',
      taxes: '₹24',
      status: ActivityRideStatus.completed,
    ),
    const ActivityRideModel(
      id: '#GJ-73812',
      serviceName: 'Go Bike',
      serviceId: 'bike',
      date: 'Yesterday, 20 Nov',
      time: '06:15 PM',
      fare: '₹65',
      pickup: 'Howrah Railway Station',
      drop: 'Esplanade Metro Station, Kolkata',
      distance: '4.8 km',
      duration: '14 mins',
      paidVia: 'Cash',
      driverName: 'Amit Mondal',
      driverVehicleNumber: 'WB 06 B 1184',
      driverRating: 4.8,
      userRating: 5.0,
      baseFare: '₹25',
      distanceFare: '₹34',
      taxes: '₹6',
      status: ActivityRideStatus.completed,
    ),
    const ActivityRideModel(
      id: '#GJ-61904',
      serviceName: 'Go Mini',
      serviceId: 'mini',
      date: '18 Nov, 2026',
      time: '11:30 AM',
      fare: '₹185',
      pickup: 'Airport Terminal 2, Kolkata',
      drop: 'New Town City Center 2, Rajarhat',
      distance: '9.2 km',
      duration: '22 mins',
      paidVia: 'Go Wallet',
      driverName: 'Subhash Das',
      driverVehicleNumber: 'WB 04 G 8821',
      driverRating: 4.9,
      userRating: 4.0,
      baseFare: '₹40',
      distanceFare: '₹127',
      taxes: '₹18',
      status: ActivityRideStatus.completed,
    ),
  ].obs;

  void changeTab(int index) {
    selectedTab.value = index;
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
    RideInvoiceDetailsSheet.show(context, ride);
  }
}
