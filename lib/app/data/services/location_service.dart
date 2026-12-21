import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/services/user_maps_service.dart';
import 'package:gojtrauser/app/widgets/location_disabled_sheet.dart';

/// Centralized Location Service for Go Jatra
/// Continuously monitors whether device location (GPS) is ON or OFF,
/// listens to system service changes in real-time, and prompts the user
/// whenever device location is disabled.
class LocationService extends GetxService with WidgetsBindingObserver {
  // Reactive flags
  final isLocationServiceEnabled = false.obs;
  final hasLocationPermission = false.obs;
  final isChecking = false.obs;
  final isPromptOpen = false.obs;
  final currentCoordinates = ''.obs;

  // Live Original Coordinates & Geocoded Address
  final livePosition = Rxn<Position>();
  final liveCoordinates = Rx<LatLng>(const LatLng(22.5726, 88.3639));
  final liveAddress = ''.obs;
  final lastPinnedCoordinates = Rxn<LatLng>();

  StreamSubscription<ServiceStatus>? _serviceStatusSub;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _initServiceStream();
  }

  /// Query live device GPS coordinates and reverse-geocode to human address
  Future<Position?> fetchOriginalLocation({bool askPermission = false}) async {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (isTest) return null;

    try {
      final hasAccess = await checkLocationStatus(showPromptIfOff: askPermission);
      if (!hasAccess) return null;

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );

      livePosition.value = pos;
      liveCoordinates.value = LatLng(pos.latitude, pos.longitude);
      currentCoordinates.value = '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';

      final addr = await reverseGeocode(pos.latitude, pos.longitude);
      liveAddress.value = addr;
      return pos;
    } catch (_) {
      return null;
    }
  }

  /// Reverse-geocode coordinates via secure GoJatra Google Maps proxy with native/OSM fallback
  Future<String> reverseGeocode(double lat, double lng) async {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (isTest) return 'Test Location';

    // 1. Try secure backend Google Geocoding API
    final backendGeo = await UserMapsService.instance.reverseGeocode(lat, lng);
    if (backendGeo.success && backendGeo.formattedAddress.isNotEmpty) {
      return backendGeo.formattedAddress;
    }

    // 2. Try native geocoding
    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = <String>[];
        if (p.name != null && p.name!.isNotEmpty && p.name != p.street) parts.add(p.name!);
        if (p.subLocality != null && p.subLocality!.isNotEmpty) parts.add(p.subLocality!);
        if (p.locality != null && p.locality!.isNotEmpty) parts.add(p.locality!);
        if (parts.isNotEmpty) return parts.join(', ');
      }
    } catch (_) {}

    // 2. Try free OpenStreetMap Nominatim reverse geocode
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1',
      );
      final res = await http.get(
        uri,
        headers: {'User-Agent': 'GoJatraUserApp/1.0.9 (com.su.gojatrauser)'},
      ).timeout(const Duration(seconds: 3));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final addr = data['address'] as Map<String, dynamic>?;
        if (addr != null) {
          final road = addr['road'] ?? addr['suburb'] ?? addr['neighbourhood'] ?? addr['amenity'];
          final city = addr['city'] ?? addr['town'] ?? addr['county'] ?? addr['state_district'];
          if (road != null && city != null) {
            return '$road, $city';
          }
        }
        final display = data['display_name'] as String?;
        if (display != null && display.isNotEmpty) {
          return display.split(',').take(3).join(', ');
        }
      }
    } catch (_) {}

    return 'Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}, Kolkata';
  }

  void _initServiceStream() {
    try {
      _serviceStatusSub = Geolocator.getServiceStatusStream().listen(
        (status) {
          final enabled = (status == ServiceStatus.enabled);
          isLocationServiceEnabled.value = enabled;
          if (enabled) {
            hasLocationPermission.value = true;
            if (isPromptOpen.value && Get.isBottomSheetOpen == true) {
              Get.back();
              isPromptOpen.value = false;
            }
          }
        },
        onError: (_) {},
      );
    } catch (_) {
      // Fallback if platform does not support stream
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // App came back to foreground (e.g. from system location toggle)
      checkLocationStatus(showPromptIfOff: false).then((granted) {
        if (granted) {
          fetchOriginalLocation();
        }
      });
    }
  }

  /// Check location status. If GPS is OFF and [showPromptIfOff] is true,
  /// opens the native system settings or the Go Jatra location prompt.
  Future<bool> checkLocationStatus({bool showPromptIfOff = true}) async {
    isChecking.value = true;
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      isLocationServiceEnabled.value = serviceEnabled;

      if (!serviceEnabled) {
        if (showPromptIfOff && !isPromptOpen.value) {
          promptEnableLocation();
        }
        isChecking.value = false;
        return false;
      }

      // Check permission
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        if (showPromptIfOff) {
          permission = await Geolocator.requestPermission();
        }
      }

      if (permission == LocationPermission.deniedForever) {
        hasLocationPermission.value = false;
        if (showPromptIfOff && !isPromptOpen.value) {
          promptPermissionSettings();
        }
        isChecking.value = false;
        return false;
      }

      if (permission == LocationPermission.denied) {
        hasLocationPermission.value = false;
        isChecking.value = false;
        return false;
      }

      hasLocationPermission.value = true;
      isLocationServiceEnabled.value = true;
      isChecking.value = false;
      return true;
    } catch (e) {
      isChecking.value = false;
      return false;
    }
  }

  /// Prompts the user with the Go Jatra Location Disabled bottom sheet
  /// and lets them toggle location via device settings.
  void promptEnableLocation() {
    if (isPromptOpen.value) return;
    isPromptOpen.value = true;

    Get.bottomSheet(
      const LocationDisabledSheet(),
      isDismissible: true,
      enableDrag: true,
      isScrollControlled: true,
    ).then((_) {
      isPromptOpen.value = false;
      // Re-verify after bottom sheet dismissed
      checkLocationStatus(showPromptIfOff: false);
    });
  }

  /// Opens the device's native location settings screen
  Future<void> openDeviceLocationSettings() async {
    try {
      await Geolocator.openLocationSettings();
    } catch (_) {
      await Geolocator.openAppSettings();
    }
  }

  /// Prompts user when location permission is permanently denied
  void promptPermissionSettings() {
    if (isPromptOpen.value) return;
    isPromptOpen.value = true;

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(22.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            SizedBox(height: 20.h),
            CircleAvatar(
              radius: 30.r,
              backgroundColor: AppColors.accentOrange.withOpacity(0.14),
              child: Icon(Icons.settings_suggest_rounded, color: AppColors.accentOrange, size: 30.sp),
            ),
            SizedBox(height: 16.h),
            Text(
              'Location Permission Required',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Go Jatra needs location permission to calculate fares and arrange your pickup point. Please grant permission in App Settings.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.sp,
                color: AppColors.softSlate,
                height: 1.4,
              ),
            ),
            SizedBox(height: 22.h),
            ElevatedButton(
              onPressed: () {
                Get.back();
                Geolocator.openAppSettings();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForestGreen,
                minimumSize: Size(double.infinity, 50.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
              ),
              child: Text(
                'Open App Settings',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(height: 10.h),
            TextButton(
              onPressed: () => Get.back(),
              child: Text(
                'Not Now',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.softSlate,
                ),
              ),
            ),
          ],
        ),
      ),
      isDismissible: true,
      enableDrag: true,
    ).then((_) {
      isPromptOpen.value = false;
      checkLocationStatus(showPromptIfOff: false);
    });
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _serviceStatusSub?.cancel();
    super.onClose();
  }
}
