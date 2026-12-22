import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/services/onboarding_service.dart';
import '../../../routes/app_pages.dart';
import '../models/onboarding_model.dart';

class OnboardingController extends GetxController {
  final PageController pageController = PageController();

  final currentIndex = 0.obs;

  static const List<OnboardingModel> _defaultPages = [
    OnboardingModel(
      eyebrow: 'FAST COMMUTE',
      headline: 'Move through the city, effortlessly.',
      body: 'Quick bike rides with verified captains and upfront fares.',
      illustrationId: 'bike',
      tag: 'FASTEST',
    ),
    OnboardingModel(
      eyebrow: 'DAILY COMFORT',
      headline: 'Comfort, whenever you need it.',
      body: 'Choose clean, air-conditioned cabs for every journey.',
      illustrationId: 'comfort',
      tag: 'COMFORT',
    ),
    OnboardingModel(
      eyebrow: 'UPFRONT FARES',
      headline: 'Know your fare before you go.',
      body: 'Transparent pricing. No bargaining. No surprises.',
      illustrationId: 'fare',
      tag: 'TRANSPARENT',
    ),
  ];

  final pages = <OnboardingModel>[..._defaultPages].obs;

  int get totalPages => pages.length;

  bool get isLastPage => totalPages > 0 && currentIndex.value >= totalPages - 1;

  @override
  void onInit() {
    super.onInit();
    _loadCachedOrRefresh();
  }

  Future<void> _loadCachedOrRefresh() async {
    final cached = OnboardingService.instance.getCachedScreens();
    if (cached.isNotEmpty) {
      pages.assignAll(cached);
    }

    await OnboardingService.instance.preloadAndCache();
    final fresh = OnboardingService.instance.getCachedScreens();

    if (fresh.isNotEmpty && _hasListChanged(pages, fresh)) {
      pages.assignAll(fresh);
      if (currentIndex.value >= pages.length) {
        currentIndex.value = 0;
        if (pageController.hasClients) {
          pageController.jumpToPage(0);
        }
      }
    } else if (fresh.isEmpty && cached.isNotEmpty) {
      pages.assignAll(_defaultPages);
      currentIndex.value = 0;
      if (pageController.hasClients) {
        pageController.jumpToPage(0);
      }
    }
  }

  bool _hasListChanged(
    List<OnboardingModel> current,
    List<OnboardingModel> next,
  ) {
    if (current.length != next.length) return true;
    for (var i = 0; i < current.length; i++) {
      if (current[i].headline != next[i].headline ||
          current[i].body != next[i].body ||
          current[i].imageUrl != next[i].imageUrl) {
        return true;
      }
    }
    return false;
  }

  void onPageChanged(int index) {
    currentIndex.value = index;
  }

  void nextPage() {
    if (currentIndex.value < totalPages - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
      );
    } else {
      getStarted();
    }
  }

  void skip() {
    getStarted();
  }

  void getStarted() {
    Get.offAllNamed(Routes.LOGIN);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
