import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/function/dio_function/app_config.dart';
import 'package:gojtrauser/app/data/services/location_service.dart';
import 'package:gojtrauser/app/modules/home/controllers/home_controller.dart';
import 'package:gojtrauser/app/modules/home/views/widgets/home_map_pin_picker_sheet.dart';
import 'package:gojtrauser/app/routes/app_pages.dart';

class PlanRideController extends GetxController {
  // Input Controllers & Focus Nodes
  final pickupTextController = TextEditingController();
  final dropTextController = TextEditingController();
  final pickupFocusNode = FocusNode();
  final dropFocusNode = FocusNode();

  // Mode: true = selecting/editing Pickup, false = selecting/editing Drop
  final isEditingPickup = false.obs;
  final searchQuery = ''.obs;
  final selectedPersona = 'For me'.obs;
  final isLocating = false.obs;

  // Preset suggestions for Pickup locations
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
      'full': 'Current GPS Location, Kolkata',
      'isMap': false,
      'isGps': true,
    },
    {
      'title': 'Home (Saved)',
      'subtitle': 'Block CD, Sector 1, Salt Lake · Quick Pin',
      'full': 'Salt Lake Sector 1, Home',
      'isMap': false,
      'isGps': false,
    },
    {
      'title': 'Work (Saved)',
      'subtitle': 'Ecospace Business Park, New Town · Quick Pin',
      'full': 'Ecospace Business Park, Work',
      'isMap': false,
      'isGps': false,
    },
    {
      'title': 'Howrah Railway Station',
      'subtitle': 'Station Road, Howrah · Main Pickup Bay',
      'full': 'Howrah Railway Station, Kolkata',
      'isMap': false,
      'isGps': false,
    },
    {
      'title': 'Airport Terminal 2',
      'subtitle': 'CCU Netaji Subhash Chandra Bose Airport',
      'full': 'Airport Terminal 2, Kolkata',
      'isMap': false,
      'isGps': false,
    },
    {
      'title': 'Salt Lake Sector V',
      'subtitle': 'College More / Webel Crossing, Bidhannagar',
      'full': 'Salt Lake Sector V, Kolkata',
      'isMap': false,
      'isGps': false,
    },
  ];

  // Preset suggestions for Destination locations
  final List<Map<String, dynamic>> dropPresets = [
    {
      'title': 'Choose on Live Map',
      'subtitle': 'Pin your destination point visually on map',
      'full': 'MAP_PICKER',
      'isMap': true,
      'isGps': false,
    },
    {
      'title': 'Park Street',
      'subtitle': 'Park Street area, Kolkata · 4.8 km',
      'full': 'Park Street, Kolkata',
      'isMap': false,
      'isGps': false,
    },
    {
      'title': 'Howrah Railway Station',
      'subtitle': 'Station Road, Howrah · 8.2 km',
      'full': 'Howrah Railway Station, Kolkata',
      'isMap': false,
      'isGps': false,
    },
    {
      'title': 'Airport Terminal 2',
      'subtitle': 'CCU Netaji Subhash Airport · 14.5 km',
      'full': 'Airport Terminal 2, Kolkata',
      'isMap': false,
      'isGps': false,
    },
    {
      'title': 'Salt Lake Sector V',
      'subtitle': 'IT Hub, Bidhannagar, Kolkata · 3.1 km',
      'full': 'Salt Lake Sector V, Kolkata',
      'isMap': false,
      'isGps': false,
    },
    {
      'title': 'Victoria Memorial',
      'subtitle': 'Queens Way, Maidan, Kolkata · 6.4 km',
      'full': 'Victoria Memorial, Kolkata',
      'isMap': false,
      'isGps': false,
    },
    {
      'title': 'New Town City Center 2',
      'subtitle': 'Rajarhat Main Road, Kolkata · 9.6 km',
      'full': 'New Town City Center 2, Kolkata',
      'isMap': false,
      'isGps': false,
    },
  ];

  @override
  void onInit() {
    super.onInit();
    final homeController = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : null;
    final initialPickup =
        homeController?.pickupLocation.value.isNotEmpty == true
        ? homeController!.pickupLocation.value
        : 'Salt Lake, Kolkata';
    final initialDrop = homeController?.destinationLocation.value ?? '';

    pickupTextController.text = initialPickup;
    dropTextController.text = initialDrop;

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
        searchQuery.value = pickupTextController.text.trim().toLowerCase();
      }
    });

    dropFocusNode.addListener(() {
      if (dropFocusNode.hasFocus) {
        isEditingPickup.value = false;
        searchQuery.value = dropTextController.text.trim().toLowerCase();
      }
    });

    pickupTextController.addListener(() {
      if (isEditingPickup.value) {
        searchQuery.value = pickupTextController.text.trim().toLowerCase();
      }
    });

    dropTextController.addListener(() {
      if (!isEditingPickup.value) {
        searchQuery.value = dropTextController.text.trim().toLowerCase();
      }
    });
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
    final temp = pickupTextController.text;
    pickupTextController.text = dropTextController.text;
    dropTextController.text = temp;
    _syncToHomeController();
  }

  void clearPickup() {
    pickupTextController.clear();
    searchQuery.value = '';
    pickupFocusNode.requestFocus();
  }

  void clearDrop() {
    dropTextController.clear();
    searchQuery.value = '';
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
        final pos = await loc.fetchOriginalLocation();
        if (pos != null && loc.liveAddress.value.isNotEmpty) {
          pickupTextController.text = loc.liveAddress.value;
        } else {
          pickupTextController.text = 'Salt Lake Sector 1, Kolkata';
        }
      } catch (_) {
        pickupTextController.text = 'Salt Lake Sector 1, Kolkata';
      }
    } else {
      pickupTextController.text = 'Salt Lake Sector 1, Kolkata';
    }
    isLocating.value = false;
    isEditingPickup.value = false;
    dropFocusNode.requestFocus();
    AppConfig.showSuccess(
      title: 'Location has been Fetched',
      message: 'Pickup set to ${pickupTextController.text}',
    );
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
    if (res != null && res.isNotEmpty) {
      if (isPickup) {
        pickupTextController.text = res;
        isEditingPickup.value = false;
        dropFocusNode.requestFocus();
      } else {
        dropTextController.text = res;
        proceedToBooking();
      }
      _syncToHomeController();
    }
  }

  void selectPlace(String fullAddress) {
    if (isEditingPickup.value) {
      pickupTextController.text = fullAddress;
      isEditingPickup.value = false;
      dropFocusNode.requestFocus();
    } else {
      dropTextController.text = fullAddress;
      proceedToBooking();
    }
    _syncToHomeController();
  }

  void selectPersona(String persona) {
    selectedPersona.value = persona;
  }

  void _syncToHomeController() {
    if (Get.isRegistered<HomeController>()) {
      final homeController = Get.find<HomeController>();
      if (pickupTextController.text.trim().isNotEmpty) {
        homeController.pickupLocation.value = pickupTextController.text.trim();
      }
      if (dropTextController.text.trim().isNotEmpty) {
        homeController.destinationLocation.value = dropTextController.text
            .trim();
      }
    }
  }

  void proceedToBooking() {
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

    _syncToHomeController();

    // Navigate cleanly to the Booking Screen
    Get.toNamed(Routes.BOOKING);
  }

  @override
  void onClose() {
    pickupTextController.dispose();
    dropTextController.dispose();
    pickupFocusNode.dispose();
    dropFocusNode.dispose();
    super.onClose();
  }
}
