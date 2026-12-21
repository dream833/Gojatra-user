import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:gojtrauser/app/data/config/app_config.dart';
import 'package:gojtrauser/app/data/services/location_service.dart';
import 'package:gojtrauser/app/data/services/user_maps_service.dart';
import 'package:gojtrauser/app/modules/home/controllers/home_controller.dart';
import 'package:gojtrauser/app/modules/home/views/widgets/home_map_pin_picker_sheet.dart';
import 'package:gojtrauser/app/routes/app_pages.dart';

class PlanRideController extends GetxController {
  final pickupTextController = TextEditingController();
  final dropTextController = TextEditingController();
  final pickupFocusNode = FocusNode();
  final dropFocusNode = FocusNode();

  final isEditingPickup = false.obs;
  final searchQuery = ''.obs;
  final selectedPersona = 'For me'.obs;
  final isLocating = false.obs;
  final isSearchingPlaces = false.obs;
  final isCheckingRoute = false.obs;

  final pickupLatLng = Rxn<LatLng>();
  final dropLatLng = Rxn<LatLng>();
  final placePredictions = <PlacePrediction>[].obs;

  Timer? _searchDebounce;
  String _placesSessionToken = UserMapsService.instance.createSessionToken();

  final List<Map<String, dynamic>> pickupPresets = [
    {
      'title': 'Choose on Live Map',
      'subtitle': 'Pin your exact pickup location visually on map',
      'full': 'MAP_PICKER',
      'isMap': true,
      'isGps': false,
    },
    {
      'title': 'Current Location',
      'subtitle': 'Use live phone GPS coordinates',
      'full': 'CURRENT_GPS',
      'isMap': false,
      'isGps': true,
    },
  ];

  final List<Map<String, dynamic>> dropPresets = [
    {
      'title': 'Choose on Live Map',
      'subtitle': 'Pin your destination point visually on map',
      'full': 'MAP_PICKER',
      'isMap': true,
      'isGps': false,
    },
  ];

  @override
  void onInit() {
    super.onInit();
    final homeController = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : null;
    pickupTextController.text = homeController?.pickupLocation.value ?? '';
    if (homeController?.pickupLat.value != null &&
        homeController?.pickupLng.value != null) {
      pickupLatLng.value = LatLng(
        homeController!.pickupLat.value!,
        homeController.pickupLng.value!,
      );
    }
    dropTextController.text = '';

    final args = Get.arguments;
    if (args is Map && args['isChangingPickup'] == true) {
      isEditingPickup.value = true;
      Future.delayed(const Duration(milliseconds: 200), () {
        pickupFocusNode.requestFocus();
      });
    } else {
      isEditingPickup.value = false;
      Future.delayed(const Duration(milliseconds: 200), () {
        dropFocusNode.requestFocus();
      });
    }

    pickupFocusNode.addListener(() {
      if (pickupFocusNode.hasFocus) {
        isEditingPickup.value = true;
        _onQueryChanged(pickupTextController.text);
      }
    });

    dropFocusNode.addListener(() {
      if (dropFocusNode.hasFocus) {
        isEditingPickup.value = false;
        _onQueryChanged(dropTextController.text);
      }
    });

    pickupTextController.addListener(() {
      if (isEditingPickup.value) {
        _onQueryChanged(pickupTextController.text);
      }
    });

    dropTextController.addListener(() {
      if (!isEditingPickup.value) {
        _onQueryChanged(dropTextController.text);
      }
    });
  }

  void _onQueryChanged(String raw) {
    final clean = raw.trim();
    searchQuery.value = clean.toLowerCase();
    _searchDebounce?.cancel();

    if (clean.length < 3) {
      placePredictions.clear();
      isSearchingPlaces.value = false;
      return;
    }

    _searchDebounce = Timer(const Duration(milliseconds: 400), () async {
      isSearchingPlaces.value = true;
      try {
        final loc = Get.isRegistered<LocationService>()
            ? Get.find<LocationService>()
            : null;
        final bias = pickupLatLng.value ?? loc?.liveCoordinates.value;
        final results = await UserMapsService.instance.autocompletePlaces(
          clean,
          lat: bias?.latitude,
          lng: bias?.longitude,
          sessionToken: _placesSessionToken,
        );
        placePredictions.assignAll(results);
      } finally {
        isSearchingPlaces.value = false;
      }
    });
  }

  Future<void> selectPrediction(PlacePrediction prediction) async {
    isSearchingPlaces.value = true;
    try {
      final details = await UserMapsService.instance.getPlaceDetails(
        prediction.placeId,
        sessionToken: _placesSessionToken,
      );
      _placesSessionToken = UserMapsService.instance.createSessionToken();

      if (!details.success || details.lat == null || details.lng == null) {
        AppConfig.showError(
          title: 'Location Error',
          message: details.message,
        );
        return;
      }

      if (isEditingPickup.value && !details.inServiceZone) {
        AppConfig.showError(
          title: 'Service Unavailable Here',
          message: 'Sorry, GoJatra pickup service is not available in this area yet.',
        );
        return;
      }

      final addr = details.formattedAddress.isNotEmpty
          ? details.formattedAddress
          : prediction.description;
      final coords = LatLng(details.lat!, details.lng!);

      if (isEditingPickup.value) {
        pickupTextController.text = addr;
        pickupLatLng.value = coords;
        isEditingPickup.value = false;
        placePredictions.clear();
        dropFocusNode.requestFocus();
      } else {
        dropTextController.text = addr;
        dropLatLng.value = coords;
        placePredictions.clear();
        _syncToHomeController();
        await proceedToBooking();
      }
      _syncToHomeController();
    } finally {
      isSearchingPlaces.value = false;
    }
  }

  void setEditingPickup(bool value) {
    isEditingPickup.value = value;
    if (value) {
      pickupFocusNode.requestFocus();
    } else {
      dropFocusNode.requestFocus();
    }
  }

  void swapLocations() {
    final tempText = pickupTextController.text;
    final tempCoords = pickupLatLng.value;
    pickupTextController.text = dropTextController.text;
    pickupLatLng.value = dropLatLng.value;
    dropTextController.text = tempText;
    dropLatLng.value = tempCoords;
    _syncToHomeController();
  }

  void clearPickup() {
    pickupTextController.clear();
    pickupLatLng.value = null;
    searchQuery.value = '';
    placePredictions.clear();
    pickupFocusNode.requestFocus();
  }

  void clearDrop() {
    dropTextController.clear();
    dropLatLng.value = null;
    searchQuery.value = '';
    placePredictions.clear();
    dropFocusNode.requestFocus();
  }

  Future<void> useCurrentGpsLocation() async {
    isLocating.value = true;
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains(
      'Test',
    );
    if (!isTest && Get.isRegistered<LocationService>()) {
      try {
        final loc = Get.find<LocationService>();
        final pos = await loc.fetchOriginalLocation(askPermission: true);
        if (pos != null && loc.liveAddress.value.isNotEmpty) {
          pickupTextController.text = loc.liveAddress.value;
          pickupLatLng.value = LatLng(pos.latitude, pos.longitude);
        } else {
          AppConfig.showError(
            title: 'Location Unavailable',
            message: 'Unable to fetch current GPS location.',
          );
        }
      } catch (_) {
        AppConfig.showError(
          title: 'Location Unavailable',
          message: 'Unable to fetch current GPS location.',
        );
      }
    }
    isLocating.value = false;
    _syncToHomeController();
  }

  Future<void> openMapPinPicker(BuildContext context) async {
    final isPickup = isEditingPickup.value;
    final initial = isPickup
        ? pickupTextController.text
        : dropTextController.text;
    final res = await HomeMapPinPickerSheet.show(
      context,
      isPickup: isPickup,
      initialLocation: initial,
    );
    final loc = Get.isRegistered<LocationService>()
        ? Get.find<LocationService>()
        : null;
    final pinned = loc?.lastPinnedCoordinates.value;

    if (res != null && res.isNotEmpty) {
      if (isPickup) {
        pickupTextController.text = res;
        if (pinned != null) pickupLatLng.value = pinned;
        isEditingPickup.value = false;
        dropFocusNode.requestFocus();
      } else {
        dropTextController.text = res;
        if (pinned != null) dropLatLng.value = pinned;
        _syncToHomeController();
        await proceedToBooking();
      }
      _syncToHomeController();
    }
  }

  void selectPersona(String persona) {
    selectedPersona.value = persona;
  }

  void _syncToHomeController() {
    if (Get.isRegistered<HomeController>()) {
      final homeController = Get.find<HomeController>();
      if (pickupTextController.text.trim().isNotEmpty) {
        homeController.pickupLocation.value = pickupTextController.text.trim();
        homeController.pickupLat.value = pickupLatLng.value?.latitude;
        homeController.pickupLng.value = pickupLatLng.value?.longitude;
      }
      if (dropTextController.text.trim().isNotEmpty) {
        homeController.destinationLocation.value = dropTextController.text
            .trim();
        homeController.destinationLat.value = dropLatLng.value?.latitude;
        homeController.destinationLng.value = dropLatLng.value?.longitude;
      }
    }
  }

  Future<void> proceedToBooking() async {
    final pickup = pickupTextController.text.trim();
    final drop = dropTextController.text.trim();

    if (pickup.isEmpty) {
      AppConfig.showError(
        title: 'Missing Pickup Location',
        message: 'Please select or enter where you want to be picked up.',
      );
      setEditingPickup(true);
      return;
    }

    if (drop.isEmpty) {
      AppConfig.showError(
        title: 'Missing Destination',
        message: 'Please choose or type your destination point.',
      );
      setEditingPickup(false);
      return;
    }

    if (pickupLatLng.value != null && UserMapsService.instance.hasAuthToken) {
      isCheckingRoute.value = true;
      try {
        final zoneCheck = await UserMapsService.instance.checkZone(
          pickupLat: pickupLatLng.value!.latitude,
          pickupLng: pickupLatLng.value!.longitude,
          dropLat: dropLatLng.value?.latitude,
          dropLng: dropLatLng.value?.longitude,
        );
        if (zoneCheck.success && !zoneCheck.serviceAvailable) {
          AppConfig.showError(
            title: 'Service Unavailable',
            message: zoneCheck.message,
          );
          return;
        }
      } finally {
        isCheckingRoute.value = false;
      }
    }

    _syncToHomeController();

    Get.toNamed(
      Routes.BOOKING,
      arguments: {
        'pickup': pickup,
        'destination': drop,
        'pickup_lat': pickupLatLng.value?.latitude,
        'pickup_lng': pickupLatLng.value?.longitude,
        'drop_lat': dropLatLng.value?.latitude,
        'drop_lng': dropLatLng.value?.longitude,
      },
    );
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    pickupTextController.dispose();
    dropTextController.dispose();
    pickupFocusNode.dispose();
    dropFocusNode.dispose();
    super.onClose();
  }
}
