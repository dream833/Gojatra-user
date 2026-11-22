import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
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

  StreamSubscription<ServiceStatus>? _serviceStatusSub;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _initServiceStream();
    checkLocationStatus(showPromptIfOff: false);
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
      checkLocationStatus(showPromptIfOff: false);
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
