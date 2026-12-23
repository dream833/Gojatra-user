import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/services/location_service.dart';
import 'package:gojtrauser/app/data/services/user_maps_service.dart';
import '../../booking/controllers/booking_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../models/pickup_spot_model.dart';

class PickupLocationController extends GetxController {
  final pickupSearchController = TextEditingController();
  final currentPickup = ''.obs;
  final searchQuery = ''.obs;
  final isLocatingGps = false.obs;
  final isLoadingSpots = false.obs;

  final allSpots = <PickupSpotModel>[].obs;
  final savedPlaces = <PickupSpotModel>[].obs;

  Timer? _searchDebounce;
  String _sessionToken = UserMapsService.instance.createSessionToken();

  LatLng _resolveUserCoordinates() {
    if (Get.isRegistered<LocationService>()) {
      return Get.find<LocationService>().liveCoordinates.value;
    }
    if (Get.isRegistered<HomeController>()) {
      final home = Get.find<HomeController>();
      if (home.pickupLat.value != null && home.pickupLng.value != null) {
        return LatLng(home.pickupLat.value!, home.pickupLng.value!);
      }
    }
    return const LatLng(22.5726, 88.3639);
  }

  String _formatDistanceLabel(double? meters) {
    if (meters == null || meters.isNaN || meters < 0) return '';
    final km = meters / 1000.0;
    if (km < 0.1) return '< 0.1 km';
    return '${km.toStringAsFixed(1)} km';
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<HomeController>()) {
      currentPickup.value = Get.find<HomeController>().pickupLocation.value;
    }

    pickupSearchController.addListener(() {
      final q = pickupSearchController.text.trim();
      searchQuery.value = q;
      _searchDebounce?.cancel();
      _searchDebounce = Timer(const Duration(milliseconds: 350), () {
        loadNearbySpots(query: q);
      });
    });

    loadNearbySpots();
  }

  Future<void> loadNearbySpots({String? query}) async {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (isTest || !UserMapsService.instance.hasAuthToken) {
      allSpots.clear();
      return;
    }

    final userCoords = _resolveUserCoordinates();
    final trimmed = (query ?? '').trim();
    final searchInput = trimmed.length >= 3
        ? trimmed
        : _buildNearbySeedQuery(currentPickup.value);

    isLoadingSpots.value = true;
    try {
      final predictions = await UserMapsService.instance.autocompletePlaces(
        searchInput,
        lat: userCoords.latitude,
        lng: userCoords.longitude,
        sessionToken: _sessionToken,
      );

      if (predictions.isEmpty) {
        allSpots.clear();
        return;
      }

      final topPredictions = predictions.take(8).toList();
      final detailResults = await Future.wait(
        topPredictions.map(
          (p) => UserMapsService.instance.getPlaceDetails(
            p.placeId,
            sessionToken: _sessionToken,
          ),
        ),
      );

      final items = <_RankedSpot>[];
      for (var i = 0; i < topPredictions.length; i++) {
        final p = topPredictions[i];
        final d = detailResults[i];
        final hasCoords = d.success && d.lat != null && d.lng != null;
        final distMeters = hasCoords
            ? Geolocator.distanceBetween(
                userCoords.latitude,
                userCoords.longitude,
                d.lat!,
                d.lng!,
              )
            : null;

        items.add(
          _RankedSpot(
            distanceMeters: distMeters ?? double.maxFinite,
            spot: PickupSpotModel(
              id: p.placeId,
              placeId: p.placeId,
              title: p.mainText.isNotEmpty ? p.mainText : p.description,
              subtitle: p.secondaryText.isNotEmpty
                  ? p.secondaryText
                  : (d.formattedAddress.isNotEmpty
                        ? d.formattedAddress
                        : p.description),
              distance: _formatDistanceLabel(distMeters),
              icon: _iconForTitle(p.description),
              lat: d.lat,
              lng: d.lng,
            ),
          ),
        );
      }

      items.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
      allSpots.assignAll(items.map((e) => e.spot).toList());
    } finally {
      isLoadingSpots.value = false;
    }
  }

  String _buildNearbySeedQuery(String address) {
    final parts = address
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && e.length >= 3 && !e.contains('+'))
        .toList();
    if (parts.isNotEmpty) {
      return '${parts.first} station bus stop';
    }
    return 'railway station bus stop';
  }

  IconData _iconForTitle(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('airport')) return Iconsax.airplane;
    if (lower.contains('bus') || lower.contains('terminus')) return Iconsax.bus;
    if (lower.contains('metro') || lower.contains('railway') || lower.contains('station')) {
      return Iconsax.routing;
    }
    if (lower.contains('park') || lower.contains('mall') || lower.contains('tower')) {
      return Iconsax.building;
    }
    return Iconsax.location;
  }

  List<PickupSpotModel> get filteredSpots => allSpots;

  void selectSpot(PickupSpotModel spot) {
    selectPickup(spot.title, lat: spot.lat, lng: spot.lng);
  }

  /// Select a pickup location and return back
  void selectPickup(String location, {double? lat, double? lng}) {
    currentPickup.value = location;
    _sessionToken = UserMapsService.instance.createSessionToken();
    HapticFeedback.selectionClick();

    if (Get.isRegistered<HomeController>()) {
      final home = Get.find<HomeController>();
      home.updatePickupLocation(location);
      if (lat != null && lng != null) {
        home.pickupLat.value = lat;
        home.pickupLng.value = lng;
      }
    }

    if (Get.isRegistered<BookingController>()) {
      final booking = Get.find<BookingController>();
      booking.pickupAddress.value = location;
      if (lat != null && lng != null) {
        booking.pickupLat.value = lat;
        booking.pickupLng.value = lng;
      }
    }

    Get.rawSnackbar(
      messageText: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Pickup set to $location',
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      backgroundColor: const Color(0xFF075B30),
      borderRadius: 12,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      duration: const Duration(seconds: 2),
      snackPosition: SnackPosition.TOP,
    );

    Get.back(result: location);
  }

  /// Automatically use device GPS location
  Future<void> useCurrentGpsLocation() async {
    isLocatingGps.value = true;
    HapticFeedback.mediumImpact();
    try {
      final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
      if (!isTest && Get.isRegistered<LocationService>()) {
        final locService = Get.find<LocationService>();
        final pos = await locService.fetchOriginalLocation(askPermission: true);
        if (pos == null) return;
        final addr = locService.liveAddress.value.trim();
        selectPickup(
          addr.isNotEmpty
              ? addr
              : '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}',
          lat: pos.latitude,
          lng: pos.longitude,
        );
      }
    } finally {
      isLocatingGps.value = false;
    }
  }

  /// Choose exact location on map
  void chooseOnMap() {
    HapticFeedback.selectionClick();
    selectPickup(currentPickup.value);
  }

  void clearSearch() {
    pickupSearchController.clear();
    searchQuery.value = '';
    loadNearbySpots();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    pickupSearchController.dispose();
    super.onClose();
  }
}

class _RankedSpot {
  final double distanceMeters;
  final PickupSpotModel spot;
  const _RankedSpot({required this.distanceMeters, required this.spot});
}
