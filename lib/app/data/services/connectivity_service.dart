import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/widgets/no_internet_sheet.dart';

/// Centralized Connectivity Service for Go Jatra
/// Continuously monitors internet status (WiFi / Mobile / None).
/// Automatically displays an animated Lottie "No Internet" sheet
/// when connection is severed, and dismisses when connection returns.
class ConnectivityService extends GetxService {
  final isOnline = true.obs;
  final isChecking = false.obs;
  final isSheetOpen = false.obs;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  @override
  void onInit() {
    super.onInit();
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (!isTest) {
      _initConnectivity();
    }
  }

  Future<void> _initConnectivity() async {
    try {
      final results = await Connectivity().checkConnectivity();
      _handleResults(results, isInitial: true);

      _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
        _handleResults(results, isInitial: false);
      });
    } catch (_) {
      // Platform fallback
    }
  }

  void _handleResults(List<ConnectivityResult> results, {bool isInitial = false}) {
    final offline = results.isEmpty || results.contains(ConnectivityResult.none);
    final previousState = isOnline.value;
    isOnline.value = !offline;

    if (offline) {
      if (!isInitial || offline) {
        showNoInternetPrompt();
      }
    } else {
      if (!previousState && isSheetOpen.value) {
        dismissNoInternetPrompt();
        Get.snackbar(
          'Connection Restored',
          'You are back online.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFF075B30),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      }
    }
  }

  /// Show the interactive No Internet Lottie Sheet
  void showNoInternetPrompt() {
    if (isSheetOpen.value) return;
    isSheetOpen.value = true;
    Get.bottomSheet(
      const NoInternetSheet(),
      isDismissible: true,
      enableDrag: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    ).then((_) {
      isSheetOpen.value = false;
    });
  }

  void dismissNoInternetPrompt() {
    if (isSheetOpen.value) {
      if (Get.isBottomSheetOpen == true) {
        Get.back();
      }
      isSheetOpen.value = false;
    }
  }

  /// Manually retry connection check
  Future<bool> retryConnection() async {
    isChecking.value = true;
    try {
      final results = await Connectivity().checkConnectivity();
      final connected = results.isNotEmpty && !results.contains(ConnectivityResult.none);
      isOnline.value = connected;

      if (connected) {
        dismissNoInternetPrompt();
        Get.snackbar(
          'Connected',
          'Internet connection active.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFF075B30),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
        isChecking.value = false;
        return true;
      } else {
        await Future.delayed(const Duration(milliseconds: 600));
        isChecking.value = false;
        Get.snackbar(
          'Still Offline',
          'Please verify your Wi-Fi or cellular connection.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF171A18),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
        return false;
      }
    } catch (_) {
      isChecking.value = false;
      return false;
    }
  }

  @override
  void onClose() {
    _connectivitySub?.cancel();
    super.onClose();
  }
}
