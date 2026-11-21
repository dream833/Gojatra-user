import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../models/onboarding_model.dart';

class OnboardingController extends GetxController {
  final PageController pageController = PageController();

  final currentIndex = 0.obs;

  final List<OnboardingModel> pages = const [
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
      body: 'Choose clean autos and air-conditioned cabs for every journey.',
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

  int get totalPages => pages.length;

  bool get isLastPage => currentIndex.value == totalPages - 1;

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
