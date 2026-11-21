import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../data/config/appcolor.dart';
import '../../home/models/ride_service_model.dart';
import '../models/ride_booking_model.dart';

class BookingController extends GetxController {
  final pickupAddress = 'Block EP, Sector V, Salt Lake City'.obs;
  final dropoffAddress = 'New Town City Center 2, Action Area II'.obs;

  late final Rx<RideServiceModel> selectedService;
  final paymentMethod = 'GoPay Balance / UPI'.obs;
  final couponCode = 'GOFIRST50'.obs;
  final discountAmount = 15.0.obs;

  final bookingStatus = RideBookingStatus.idle.obs;
  final otp = '4829'.obs;
  final captainName = 'Rajesh Sen'.obs;
  final vehicleNumber = 'WB 08 BD 4912'.obs;
  final captainRating = 4.92.obs;
  final totalTrips = 8350.obs;

  Timer? _searchTimer;

  final List<RideServiceModel> availableVehicles = [
    const RideServiceModel(
      id: 'bike',
      name: 'Go Bike',
      description: 'Quickest & pocket-friendly',
      icon: Iconsax.routing,
      eta: '2 min',
      price: 35.0,
      originalPrice: 48.0,
      badgeText: 'FASTEST',
      badgeColor: AppColors.primary,
      themeColor: AppColors.primary,
      capacity: 1,
    ),
    const RideServiceModel(
      id: 'auto',
      name: 'Go Auto',
      description: 'Zero-surge doorstep ride',
      icon: Iconsax.car,
      eta: '3 min',
      price: 65.0,
      originalPrice: 80.0,
      badgeText: 'POPULAR',
      badgeColor: AppColors.accentOrange,
      themeColor: AppColors.accentOrange,
      capacity: 3,
    ),
    const RideServiceModel(
      id: 'cab_mini',
      name: 'Go Cab Mini',
      description: 'Comfy AC hatchback',
      icon: Iconsax.car,
      eta: '4 min',
      price: 129.0,
      originalPrice: 155.0,
      badgeText: 'AC COMFORT',
      badgeColor: Color(0xFF2563EB),
      themeColor: Color(0xFF2563EB),
      capacity: 4,
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      if (args['service'] != null) {
        selectedService = (args['service'] as RideServiceModel).obs;
      } else {
        selectedService = availableVehicles.first.obs;
      }
      if (args['pickup'] != null) {
        pickupAddress.value = args['pickup'] as String;
      }
      if (args['destination'] != null) {
        dropoffAddress.value = args['destination'] as String;
      }
    } else {
      selectedService = availableVehicles.first.obs;
    }
  }

  void selectVehicle(RideServiceModel service) {
    selectedService.value = service;
  }

  double get finalFare {
    final base = selectedService.value.price;
    final discounted = base - discountAmount.value;
    return discounted > 10 ? discounted : 10.0;
  }

  void startBooking() {
    bookingStatus.value = RideBookingStatus.searchingDriver;

    // Simulate finding a nearby captain after 2.5 seconds
    _searchTimer = Timer(const Duration(milliseconds: 2500), () {
      bookingStatus.value = RideBookingStatus.driverAssigned;
    });
  }

  void cancelBooking() {
    _searchTimer?.cancel();
    bookingStatus.value = RideBookingStatus.idle;
  }

  void switchPaymentMethod(String method) {
    paymentMethod.value = method;
  }

  @override
  void onClose() {
    _searchTimer?.cancel();
    super.onClose();
  }
}
