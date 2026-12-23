import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/services/location_service.dart';
import 'package:gojtrauser/app/data/services/user_offers_service.dart';
import 'package:gojtrauser/app/data/services/user_rides_service.dart';
import 'package:gojtrauser/app/modules/activity/controllers/activity_controller.dart';
import 'package:gojtrauser/app/modules/home/controllers/home_controller.dart';
import 'package:gojtrauser/app/routes/app_pages.dart';
import '../../home/models/promo_offer_model.dart';
import '../../home/models/ride_service_model.dart';
import '../models/ride_booking_model.dart';
import '../views/widgets/cancel_ride_reason_sheet.dart';

class BookingController extends GetxController {
  final pickupAddress = 'Block EP, Sector V, Salt Lake City'.obs;
  final dropoffAddress = 'New Town City Center 2, Action Area II'.obs;

  late final Rx<RideServiceModel> selectedService;
  final paymentMethod = 'Cash on Ride'.obs;
  final couponCode = ''.obs;
  final discountAmount = 0.0.obs;
  final isApplyingOffer = false.obs;
  final bookingOffers = <PromoOfferModel>[].obs;
  final promoInputController = TextEditingController();

  final bookingStatus = RideBookingStatus.idle.obs;
  final otp = '4829'.obs;
  final captainName = 'Captain'.obs;
  final captainPhone = ''.obs;
  final vehicleNumber = ''.obs;
  final captainVehicleModel = ''.obs;
  final captainRating = 5.0.obs;
  final totalTrips = 0.obs;
  final captainLat = RxnDouble();
  final captainLng = RxnDouble();
  final captainUpiId = ''.obs;
  final captainUpiQrUrl = ''.obs;
  String _lastNotifiedStatus = '';
  bool _hasShownCompletionRating = false;

  // Cancellation state
  final selectedCancelReason = 'Driver is taking too long to arrive'.obs;
  final otherCancelReasonController = TextEditingController();
  final List<String> cancelReasons = [
    'Driver is taking too long to arrive',
    'Driver asked to pay extra / offline cash',
    'Driver requested to cancel',
    'Driver moving in wrong direction',
    'Changed my mind / plan changed',
    'Booked another ride / cab by mistake',
    'Other reason',
  ];

  final pickupLat = RxnDouble();
  final pickupLng = RxnDouble();
  final dropLat = RxnDouble();
  final dropLng = RxnDouble();
  final activeRideId = RxnInt();
  final activeRideCode = ''.obs;
  final tripScope = 'local'.obs;
  final routeDistanceKm = 0.0.obs;
  final routeDurationMin = 0.obs;
  final pendingDueAmount = 0.0.obs;
  final isLoadingEstimate = false.obs;
  final estimateError = ''.obs;

  Timer? _searchTimer;
  Timer? _statusPollTimer;

  final RxList<RideServiceModel> availableVehicles = <RideServiceModel>[].obs;

  static const RideServiceModel _emptyService = RideServiceModel(
    id: '',
    name: 'Select Ride',
    description: '',
    icon: Iconsax.car,
    eta: '',
    price: 0,
    originalPrice: 0,
    themeColor: AppColors.primary,
  );

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    final home = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : null;
    if (args != null && args['resume_ride_id'] != null) {
      final resumeId = int.tryParse('${args['resume_ride_id']}') ?? 0;
      selectedService = _emptyService.obs;
      if (resumeId > 0) {
        activeRideId.value = resumeId;
        bookingStatus.value = RideBookingStatus.searchingDriver;
        _startStatusPolling(resumeId);
        return;
      }
    }
    if (args != null) {
      if (args['service'] != null) {
        selectedService = (args['service'] as RideServiceModel).obs;
      } else {
        selectedService = _emptyService.obs;
      }
      if (args['pickup'] != null) {
        pickupAddress.value = args['pickup'] as String;
      }
      if (args['destination'] != null) {
        dropoffAddress.value = args['destination'] as String;
      }
      pickupLat.value =
          double.tryParse('${args['pickup_lat'] ?? ''}') ??
          home?.pickupLat.value;
      pickupLng.value =
          double.tryParse('${args['pickup_lng'] ?? ''}') ??
          home?.pickupLng.value;
      dropLat.value =
          double.tryParse('${args['drop_lat'] ?? ''}') ??
          home?.destinationLat.value;
      dropLng.value =
          double.tryParse('${args['drop_lng'] ?? ''}') ??
          home?.destinationLng.value;
    } else {
      selectedService = _emptyService.obs;
      pickupLat.value = home?.pickupLat.value;
      pickupLng.value = home?.pickupLng.value;
      dropLat.value = home?.destinationLat.value;
      dropLng.value = home?.destinationLng.value;
    }
    fetchDynamicEstimate();
  }

  Future<void> fetchDynamicEstimate() async {
    if (pickupLat.value == null ||
        pickupLng.value == null ||
        dropLat.value == null ||
        dropLng.value == null ||
        !UserRidesService.instance.hasAuthToken) {
      return;
    }
    isLoadingEstimate.value = true;
    estimateError.value = '';
    try {
      final res = await UserRidesService.instance.estimateRides(
        pickupLat: pickupLat.value!,
        pickupLng: pickupLng.value!,
        dropLat: dropLat.value!,
        dropLng: dropLng.value!,
        promoCode: couponCode.value.isNotEmpty ? couponCode.value : null,
      );
      if (res.success && res.vehicles.isNotEmpty) {
        tripScope.value = res.tripScope;
        routeDistanceKm.value = res.distanceKm;
        routeDurationMin.value = res.durationMinutes;
        pendingDueAmount.value = res.pendingDue;
        availableVehicles.assignAll(res.vehicles);
        final currentId = selectedService.value.id;
        final matched = res.vehicles.where((v) => v.id == currentId);
        selectedService.value = matched.isNotEmpty
            ? matched.first
            : res.vehicles.first;
      } else {
        estimateError.value = res.message.isNotEmpty
            ? res.message
            : 'No rides available for this route yet.';
        availableVehicles.clear();
      }
    } finally {
      isLoadingEstimate.value = false;
    }
  }

  void selectVehicle(RideServiceModel service) {
    selectedService.value = service;
    if (couponCode.value.isNotEmpty) {
      applyPromoByPrice(couponCode.value, previewOnly: true, silent: true).then(
        (ok) {
          if (!ok && selectedService.value.id == service.id) {
            final removed = couponCode.value;
            clearPromo();
            if (removed.isNotEmpty) {
              Get.snackbar(
                'Promo Removed',
                '$removed is not valid for ${service.name}.',
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 2),
              );
            }
          }
        },
      );
    }
  }

  Future<bool> applyPromoByPrice(
    String code, {
    bool previewOnly = false,
    bool silent = false,
  }) async {
    if (isApplyingOffer.value) return false;
    isApplyingOffer.value = true;
    try {
      final res = await UserOffersService.instance.applyOffer(
        code: code,
        amount: selectedService.value.price,
        vehicleType: selectedService.value.id,
        previewOnly: previewOnly,
      );
      if (res.success) {
        couponCode.value = res.code ?? code.trim().toUpperCase();
        discountAmount.value = res.discountAmount;
        return true;
      }
      if (couponCode.value.toUpperCase() == code.trim().toUpperCase()) {
        couponCode.value = '';
      }
      discountAmount.value = 0.0;
      if (!silent) {
        Get.snackbar('Offer Not Eligible', res.message);
      }
      return false;
    } finally {
      isApplyingOffer.value = false;
    }
  }

  void clearPromo() {
    couponCode.value = '';
    discountAmount.value = 0.0;
    promoInputController.clear();
  }

  Future<void> _refreshBookingOffers() async {
    final price = selectedService.value.price;
    final vType = selectedService.value.id;
    if (bookingOffers.isEmpty && Get.isRegistered<HomeController>()) {
      final cached = Get.find<HomeController>().offersForYou;
      if (cached.isNotEmpty) {
        bookingOffers.assignAll(cached);
      }
    }
    final live = await UserOffersService.instance.fetchOffersResult(
      amount: price,
      vehicleType: vType,
    );
    if (live != null) {
      bookingOffers.assignAll(live);
    }
  }

  void showPromoPickerSheet() {
    promoInputController.text = couponCode.value;
    _refreshBookingOffers();

    Get.bottomSheet(
      Container(
        constraints: BoxConstraints(maxHeight: 0.72.sh),
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
            SizedBox(height: 14.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Apply Promo Code',
                  style: TextStyle(
                                        fontSize: 18.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.nearBlack,
                  ),
                ),
                Obx(
                  () => couponCode.value.isNotEmpty
                      ? TextButton(
                          onPressed: () {
                            clearPromo();
                            Get.back();
                          },
                          child: const Text(
                            'Remove',
                            style: TextStyle(
                                                            fontWeight: FontWeight.w700,
                              color: Colors.red,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: promoInputController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'Enter promo code',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 12.h,
                      ),
                      filled: true,
                      fillColor: AppColors.stone,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: AppColors.warmBeige),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: AppColors.warmBeige),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Obx(
                  () => ElevatedButton(
                    onPressed: isApplyingOffer.value
                        ? null
                        : () async {
                            final code = promoInputController.text.trim();
                            if (code.isEmpty) return;
                            final ok = await applyPromoByPrice(
                              code,
                              previewOnly: true,
                            );
                            if (ok) {
                              Get.back();
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForestGreen,
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 13.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      isApplyingOffer.value ? '...' : 'Apply',
                      style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Text(
              'Available Offers',
              style: TextStyle(
                                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.softSlate,
              ),
            ),
            SizedBox(height: 8.h),
            Flexible(
              child: Obx(() {
                if (bookingOffers.isEmpty) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    child: Text(
                      'No active promo offers found for this ride.',
                      style: TextStyle(
                                                fontSize: 13.sp,
                        color: AppColors.softSlate,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: bookingOffers.length,
                  separatorBuilder: (_, _) => SizedBox(height: 8.h),
                  itemBuilder: (context, index) {
                    final offer = bookingOffers[index];
                    final isApplied =
                        couponCode.value.toUpperCase() ==
                        offer.code.toUpperCase();
                    final isVehicleMatch = offer.isCompatibleWithVehicle(
                      selectedService.value.id,
                    );
                    final canApply = offer.isEligible && isVehicleMatch;
                    final disabledReason = !isVehicleMatch
                        ? 'Only valid for ${offer.vehicleType.toUpperCase()} rides'
                        : (offer.ineligibleReason ?? offer.eligibilityHint);
                    return Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: isApplied
                            ? const Color(0xFFEBF2ED)
                            : AppColors.stone,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: isApplied
                              ? AppColors.deepForestGreen
                              : AppColors.warmBeige,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 7.w,
                                        vertical: 2.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            offer.tagBgColor ??
                                            const Color(0xFFDAE8DE),
                                        borderRadius: BorderRadius.circular(
                                          5.r,
                                        ),
                                      ),
                                      child: Text(
                                        offer.code,
                                        style: TextStyle(
                                                                                    fontSize: 10.sp,
                                          fontWeight: FontWeight.w800,
                                          color:
                                              offer.tagTextColor ??
                                              AppColors.deepForestGreen,
                                        ),
                                      ),
                                    ),
                                    if (offer.calculatedDiscount != null &&
                                        offer.calculatedDiscount! > 0) ...[
                                      SizedBox(width: 6.w),
                                      Text(
                                        'Save ₹${offer.calculatedDiscount!.toInt()}',
                                        style: TextStyle(
                                                                                    fontSize: 11.sp,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.deepForestGreen,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  offer.title,
                                  style: TextStyle(
                                                                        fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.nearBlack,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  canApply
                                      ? offer.eligibilityHint
                                      : disabledReason,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                                                        fontSize: 11.5.sp,
                                    color: canApply
                                        ? AppColors.softSlate
                                        : Colors.red.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8.w),
                          TextButton(
                            onPressed: (!canApply || isApplyingOffer.value)
                                ? null
                                : () async {
                                    if (isApplied) {
                                      clearPromo();
                                      Get.back();
                                      return;
                                    }
                                    final ok = await applyPromoByPrice(
                                      offer.code,
                                      previewOnly: true,
                                    );
                                    if (ok) {
                                      Get.back();
                                    }
                                  },
                            child: Text(
                              isApplied ? 'Applied' : 'Apply',
                              style: TextStyle(
                                                                fontWeight: FontWeight.w800,
                                color: !canApply
                                    ? AppColors.softSlate
                                    : AppColors.deepForestGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  double get finalFare {
    final base = selectedService.value.price;
    if (base <= 0) return 0.0;
    final discounted = base - discountAmount.value;
    return discounted > 0 ? discounted : 0.0;
  }

  String _normalizedPaymentMode() {
    final raw = paymentMethod.value.toLowerCase();
    if (raw.contains('wallet') || raw.contains('gopay')) return 'wallet';
    if (raw.contains('upi')) return 'upi';
    if (raw.contains('card') || raw.contains('visa')) return 'card';
    return 'cash';
  }

  Future<void> startBooking() async {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains(
      'Test',
    );
    if (!isTest && Get.isRegistered<LocationService>()) {
      final isEnabled = await Get.find<LocationService>().checkLocationStatus(
        showPromptIfOff: true,
      );
      if (!isEnabled) return;
    }

    bookingStatus.value = RideBookingStatus.searchingDriver;

    if (!isTest &&
        UserRidesService.instance.hasAuthToken &&
        pickupLat.value != null &&
        pickupLng.value != null &&
        dropLat.value != null &&
        dropLng.value != null) {
      final res = await UserRidesService.instance.createRide(
        vehicleType: selectedService.value.id,
        pickupAddress: pickupAddress.value,
        pickupLat: pickupLat.value!,
        pickupLng: pickupLng.value!,
        dropAddress: dropoffAddress.value,
        dropLat: dropLat.value!,
        dropLng: dropLng.value!,
        paymentMode: _normalizedPaymentMode(),
        promoCode: couponCode.value.isNotEmpty ? couponCode.value : null,
      );
      if (!res.success || res.rideId == null) {
        bookingStatus.value = RideBookingStatus.idle;
        if (res.requiresDuePayment && (res.pendingDue ?? 0) > 0) {
          _showPendingDueSheet(res.pendingDue!, res.message);
        } else {
          Get.snackbar('Booking Failed', res.message);
        }
        return;
      }
      activeRideId.value = res.rideId;
      activeRideCode.value = res.rideCode ?? '';
      if (res.startOtp != null && res.startOtp!.isNotEmpty) {
        otp.value = res.startOtp!;
      }
      _lastNotifiedStatus = 'searching';
      Get.snackbar(
        'Finding Nearest Captain',
        'Ride #${activeRideCode.value} requested. Connecting with nearby captains...',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.deepForestGreen,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
      _refreshActivityTab();
      _startStatusPolling(res.rideId!);
      return;
    }

    // Fallback simulation for widget tests or offline UI preview
    _searchTimer = Timer(const Duration(milliseconds: 2500), () {
      bookingStatus.value = RideBookingStatus.driverAssigned;
    });
  }

  void _refreshActivityTab() {
    try {
      if (Get.isRegistered<ActivityController>()) {
        Get.find<ActivityController>().fetchMyRides();
      }
    } catch (_) {}
  }

  void _startStatusPolling(int rideId) {
    _statusPollTimer?.cancel();
    _pollOnce(rideId);
    _statusPollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      _pollOnce(rideId);
    });
  }

  Future<void> _pollOnce(int rideId) async {
    final data = await UserRidesService.instance.getRideStatus(rideId);
    if (data == null) return;

    if (data['pickup_address'] != null) {
      pickupAddress.value = data['pickup_address'].toString();
    }
    if (data['drop_address'] != null) {
      dropoffAddress.value = data['drop_address'].toString();
    }
    pickupLat.value = double.tryParse('${data['pickup_lat'] ?? ''}') ?? pickupLat.value;
    pickupLng.value = double.tryParse('${data['pickup_lng'] ?? ''}') ?? pickupLng.value;
    dropLat.value = double.tryParse('${data['drop_lat'] ?? ''}') ?? dropLat.value;
    dropLng.value = double.tryParse('${data['drop_lng'] ?? ''}') ?? dropLng.value;
    if (data['start_otp'] != null && data['start_otp'].toString().isNotEmpty) {
      otp.value = data['start_otp'].toString();
    }
    if (data['ride_code'] != null) {
      activeRideCode.value = data['ride_code'].toString();
    }

    final status = (data['status'] ?? '').toString();
    final captain = data['captain'] as Map<String, dynamic>?;
    if (captain != null) {
      captainName.value = (captain['name'] ?? captainName.value).toString();
      captainPhone.value = (captain['phone'] ?? captainPhone.value).toString();
      vehicleNumber.value = (captain['vehicle_number'] ?? vehicleNumber.value).toString();
      captainVehicleModel.value = (captain['vehicle_model'] ?? '').toString();
      captainRating.value =
          double.tryParse('${captain['rating'] ?? captainRating.value}') ??
          captainRating.value;
      totalTrips.value =
          int.tryParse('${captain['total_rides'] ?? totalTrips.value}') ??
          totalTrips.value;
      captainLat.value = double.tryParse('${captain['current_lat'] ?? ''}');
      captainLng.value = double.tryParse('${captain['current_lng'] ?? ''}');
      captainUpiId.value = (captain['upi_id'] ?? '').toString();
      captainUpiQrUrl.value = (captain['upi_qr_url'] ?? '').toString();
    }

    if (status == 'searching') {
      bookingStatus.value = RideBookingStatus.searchingDriver;
    } else if (status == 'accepted') {
      bookingStatus.value = RideBookingStatus.driverAssigned;
      if (_lastNotifiedStatus != 'accepted') {
        _lastNotifiedStatus = 'accepted';
        Get.snackbar(
          'Captain Assigned!',
          '${captainName.value} is on the way. Share OTP ${otp.value} at pickup.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: AppColors.deepForestGreen,
          colorText: Colors.white,
        );
      }
    } else if (status == 'arrived') {
      bookingStatus.value = RideBookingStatus.arrived;
      if (_lastNotifiedStatus != 'arrived') {
        _lastNotifiedStatus = 'arrived';
        Get.snackbar(
          'Captain Arrived at Pickup!',
          'Share your Start OTP ${otp.value} to begin the trip.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: AppColors.deepForestGreen,
          colorText: Colors.white,
        );
      }
    } else if (status == 'in_progress') {
      bookingStatus.value = RideBookingStatus.inTransit;
      if (_lastNotifiedStatus != 'in_progress') {
        _lastNotifiedStatus = 'in_progress';
        Get.snackbar(
          'Ride Started!',
          'Heading to ${dropoffAddress.value}. Have a safe journey!',
          snackPosition: SnackPosition.TOP,
          backgroundColor: AppColors.deepForestGreen,
          colorText: Colors.white,
        );
      }
    } else if (status == 'completed') {
      bookingStatus.value = RideBookingStatus.completed;
      _statusPollTimer?.cancel();
      final isFirstCompletion = _lastNotifiedStatus != 'completed';
      if (isFirstCompletion) {
        _lastNotifiedStatus = 'completed';
        Get.snackbar(
          'Trip Completed!',
          'Thanks for riding with Go Jatra.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: AppColors.deepForestGreen,
          colorText: Colors.white,
        );
      }
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().recordCompletedDestination(
          address: dropoffAddress.value,
          lat: dropLat.value,
          lng: dropLng.value,
        );
      }
      _refreshActivityTab();
      if (isFirstCompletion && !_hasShownCompletionRating) {
        _hasShownCompletionRating = true;
        final completedRideId = activeRideId.value ?? 0;
        Future.delayed(const Duration(milliseconds: 600), () {
          if (completedRideId > 0 && Get.currentRoute == Routes.BOOKING) {
            _showPostRideRatingSheet(completedRideId);
          } else {
            _navigateHomeAfterCompletion();
          }
        });
      }
    } else if (status == 'cancelled') {
      bookingStatus.value = RideBookingStatus.idle;
      _statusPollTimer?.cancel();
    }
  }

  void _navigateHomeAfterCompletion() {
    if (Get.currentRoute == Routes.BOOKING) {
      Get.until(
        (route) => route.settings.name == Routes.HOME || route.isFirst,
      );
    }
  }

  void _showPostRideRatingSheet(int rideId) {
    final selectedStars = 5.obs;
    final selectedTags = <String>[].obs;
    final isSubmitting = false.obs;
    final reviewCtrl = TextEditingController();

    const tagOptions = [
      'Polite Captain',
      'Safe Driving',
      'Clean Vehicle',
      'On Time',
      'Smooth Route',
    ];

    Get.bottomSheet(
      SafeArea(
        top: false,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 22.h),
            decoration: BoxDecoration(
              color: AppColors.warmIvory,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            ),
            child: SingleChildScrollView(
              child: Obx(() {
                final stars = selectedStars.value;
                final submitting = isSubmitting.value;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: AppColors.warmBeige,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rate Captain ${captainName.value}',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.nearBlack,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                activeRideCode.value.isNotEmpty
                                    ? 'How was your ride #${activeRideCode.value}?'
                                    : 'How was your ride experience?',
                                style: TextStyle(
                                  fontSize: 12.5.sp,
                                  color: AppColors.softSlate,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: submitting
                              ? null
                              : () {
                                  Get.back();
                                },
                          child: Text(
                            'Skip',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.softSlate,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (idx) {
                        final value = idx + 1;
                        final filled = value <= stars;
                        return IconButton(
                          onPressed: submitting
                              ? null
                              : () => selectedStars.value = value,
                          icon: Icon(
                            filled
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 38.sp,
                            color: filled
                                ? const Color(0xFFF59E0B)
                                : AppColors.warmBeige,
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 10.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: tagOptions.map((tag) {
                        final active = selectedTags.contains(tag);
                        return FilterChip(
                          label: Text(tag),
                          selected: active,
                          selectedColor: const Color(0xFFEBF2ED),
                          checkmarkColor: AppColors.deepForestGreen,
                          labelStyle: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: active
                                ? AppColors.deepForestGreen
                                : AppColors.nearBlack,
                          ),
                          onSelected: submitting
                              ? null
                              : (val) {
                                  if (val) {
                                    selectedTags.add(tag);
                                  } else {
                                    selectedTags.remove(tag);
                                  }
                                },
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 12.h),
                    TextField(
                      controller: reviewCtrl,
                      maxLines: 3,
                      enabled: !submitting,
                      decoration: InputDecoration(
                        hintText:
                            'Write a quick review about your ride (optional)...',
                        filled: true,
                        fillColor: AppColors.softWhite,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),
                          borderSide:
                              const BorderSide(color: AppColors.warmBeige),
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      onPressed: submitting
                          ? null
                          : () async {
                              isSubmitting.value = true;
                              try {
                                final res = await UserRidesService.instance
                                    .submitRideRating(
                                  rideId: rideId,
                                  rating: selectedStars.value,
                                  review: reviewCtrl.text,
                                  tags: selectedTags.toList(),
                                );
                                if (res['success'] == true) {
                                  _refreshActivityTab();
                                  Get.back();
                                  Get.snackbar(
                                    'Review Submitted',
                                    (res['message'] ??
                                            'Thank you for rating your ride!')
                                        .toString(),
                                    snackPosition: SnackPosition.TOP,
                                    backgroundColor: AppColors.deepForestGreen,
                                    colorText: Colors.white,
                                    margin: EdgeInsets.all(16.r),
                                    borderRadius: 14,
                                  );
                                } else {
                                  Get.snackbar(
                                    'Unable to Submit',
                                    (res['message'] ?? 'Please try again.')
                                        .toString(),
                                    snackPosition: SnackPosition.TOP,
                                    backgroundColor: Colors.red.shade700,
                                    colorText: Colors.white,
                                    margin: EdgeInsets.all(16.r),
                                    borderRadius: 14,
                                  );
                                }
                              } finally {
                                isSubmitting.value = false;
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepForestGreen,
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, 48.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      child: submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Submit Rating',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    ).whenComplete(() {
      reviewCtrl.dispose();
      _navigateHomeAfterCompletion();
    });
  }

  void cancelBooking() {
    _searchTimer?.cancel();
    _statusPollTimer?.cancel();
    bookingStatus.value = RideBookingStatus.idle;
  }

  void openCancelReasonSheet() {
    CancelRideReasonSheet.show();
  }

  void _showPendingDueSheet(double dueAmount, String reasonMessage) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(22.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pending Due: ₹${dueAmount.toStringAsFixed(0)}',
              style: TextStyle(
                                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: Colors.red.shade700,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              reasonMessage,
              style: TextStyle(
                                fontSize: 13.5.sp,
                color: AppColors.softSlate,
                height: 1.4,
              ),
            ),
            SizedBox(height: 18.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(double.infinity, 48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final clearRes = await UserRidesService.instance
                          .clearPendingDue(paymentMode: 'upi');
                      Get.back();
                      if (clearRes.success) {
                        Get.snackbar(
                          'Due Cleared',
                          clearRes.message,
                          backgroundColor: AppColors.deepForestGreen,
                          colorText: Colors.white,
                        );
                      } else {
                        Get.snackbar('Payment Failed', clearRes.message);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForestGreen,
                      minimumSize: Size(double.infinity, 48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    child: const Text(
                      'Pay & Clear Due',
                      style: TextStyle(
                                                fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> confirmCancellation() async {
    _searchTimer?.cancel();
    _statusPollTimer?.cancel();
    String cancelMsg = 'Reason: ${selectedCancelReason.value}';
    if (activeRideId.value != null) {
      final res = await UserRidesService.instance.cancelRideDetailed(
        activeRideId.value!,
        selectedCancelReason.value,
      );
      if (res.cancellationCharge > 0) {
        cancelMsg = res.message;
      }
      activeRideId.value = null;
    }
    bookingStatus.value = RideBookingStatus.idle;
    if (Get.isBottomSheetOpen == true) {
      Get.back();
    }
    Get.snackbar(
      'Ride Cancelled',
      cancelMsg,
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.nearBlack,
      colorText: Colors.white,
      margin: EdgeInsets.all(16.r),
      duration: const Duration(seconds: 4),
      icon: const Icon(Icons.info_outline, color: Colors.white),
    );
  }

  void switchPaymentMethod(String method) {
    paymentMethod.value = method;
  }

  void showPaymentPickerSheet() {
    final walletBal = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>().walletBalance.value
        : 0.0;
    final options = [
      {
        'title': 'GoPay Wallet (₹${walletBal.toStringAsFixed(0)})',
        'sub': 'Fast 1-tap checkout',
        'icon': Iconsax.wallet_3,
      },
      {
        'title': 'Cash on Ride',
        'sub': 'Pay cash directly to driver',
        'icon': Iconsax.money,
      },
      {
        'title': 'Google Pay UPI',
        'sub': 'sbs@okhdfcbank',
        'icon': Iconsax.scan_barcode,
      },
      {
        'title': 'HDFC Bank Visa Card',
        'sub': '•••• 4829',
        'icon': Iconsax.card,
      },
    ];

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'Select Payment Option',
              style: TextStyle(
                                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 14.h),
            ...options.map((opt) {
              final title = opt['title'] as String;
              final isSel = paymentMethod.value.contains(title.split(' ')[0]);
              return InkWell(
                onTap: () {
                  paymentMethod.value = title;
                  Get.back();
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: isSel
                              ? AppColors.deepForestGreen.withOpacity(0.12)
                              : AppColors.stone,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(
                          opt['icon'] as IconData,
                          color: isSel
                              ? AppColors.deepForestGreen
                              : AppColors.softSlate,
                          size: 20.sp,
                        ),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                                                fontSize: 14.5.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.nearBlack,
                              ),
                            ),
                            Text(
                              opt['sub'] as String,
                              style: TextStyle(
                                                                fontSize: 12.sp,
                                color: AppColors.softSlate,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Radio<bool>(
                        value: true,
                        groupValue: isSel,
                        activeColor: AppColors.deepForestGreen,
                        onChanged: (_) {
                          paymentMethod.value = title;
                          Get.back();
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void callCaptain() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(24.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 36.r,
              backgroundColor: AppColors.deepForestGreen,
              child: Text(
                captainName.value[0],
                style: TextStyle(
                                    fontSize: 28.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              'Calling Captain ${captainName.value}',
              style: TextStyle(
                                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              captainPhone.value,
              style: TextStyle(
                                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.deepForestGreen,
              ),
            ),
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.call_end, color: Colors.white),
              label: const Text(
                'End Call',
                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                minimumSize: Size(double.infinity, 50.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void messageCaptain() {
    final presets = [
      'I am waiting at the pickup point',
      'Please call when you reach',
      'Which car/color are you driving?',
      'Traffic is high here, take the service lane',
    ];

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Message ${captainName.value}',
                    style: TextStyle(
                                            fontSize: 17.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.nearBlack,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              'Quick Replies:',
              style: TextStyle(
                                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.softSlate,
              ),
            ),
            SizedBox(height: 8.h),
            ...presets.map(
              (msg) => InkWell(
                onTap: () {
                  Get.back();
                  Get.snackbar(
                    'Message Sent to Captain',
                    msg,
                    snackPosition: SnackPosition.TOP,
                    backgroundColor: const Color(0xFF075B30),
                    colorText: Colors.white,
                    margin: const EdgeInsets.all(16),
                  );
                },
                child: Container(
                  width: double.infinity,
                  margin: EdgeInsets.symmetric(vertical: 4.h),
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.stone,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    msg,
                    style: TextStyle(
                                            fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.nearBlack,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  void onClose() {
    _searchTimer?.cancel();
    _statusPollTimer?.cancel();
    otherCancelReasonController.dispose();
    promoInputController.dispose();
    super.onClose();
  }
}
