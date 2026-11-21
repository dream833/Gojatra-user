import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Controller dedicated to managing the bottom navigation bar state and interactions
class BottomNavController extends GetxController {
  // Active selected tab index (0: Home, 1: Activity, 2: Offers, 3: Profile)
  final currentIndex = 0.obs;

  // Visibility toggle for hiding/showing bottom bar (e.g. during booking sheet, search modal)
  final isVisible = true.obs;

  // Unread / badge indicators
  final hasNewOffers = true.obs;
  final activeRidesCount = 0.obs;

  /// Switch the active bottom navigation tab
  void changeTab(int index) {
    if (currentIndex.value != index) {
      HapticFeedback.selectionClick();
      currentIndex.value = index;
    }
  }

  /// Make bottom navigation bar visible
  void showBottomBar() {
    isVisible.value = true;
  }

  /// Hide bottom navigation bar
  void hideBottomBar() {
    isVisible.value = false;
  }

  /// Reset to Home tab
  void goToHome() {
    changeTab(0);
  }

  /// Go to Activity tab
  void goToActivity() {
    changeTab(1);
  }

  /// Go to Offers tab
  void goToOffers() {
    changeTab(2);
  }

  /// Go to Profile tab
  void goToProfile() {
    changeTab(3);
  }
}
