import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/functions/app_config.dart' as fn_cfg;
import '../../../data/services/onboarding_service.dart';
import '../../../data/services/user_offers_service.dart';
import '../../../routes/app_pages.dart';
import '../models/splash_feature_model.dart';

class SplashController extends GetxController with GetSingleTickerProviderStateMixin {
  late AnimationController animationController;
  late Animation<double> logoScaleAnimation;
  late Animation<double> logoFadeAnimation;
  late Animation<double> contentFadeAnimation;
  late Animation<Offset> contentSlideAnimation;

  final splashFeatures = const [
    SplashFeatureModel(
      title: 'Bike • Auto • Cab',
      subtitle: 'Fastest daily commute at your fingertips',
    ),
  ];

  final isLoaded = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initAnimations();
    final token = fn_cfg.getBox.read(fn_cfg.USER_TOKEN)?.toString().trim();
    if (token != null && token.isNotEmpty) {
      UserOffersService.instance.fetchOffersResult().then((offers) {
        if (offers != null) {
          fn_cfg.getBox.write(
            'cached_home_offers',
            offers.map((o) => o.toJson()).toList(),
          );
        }
      }).catchError((_) {});
    } else {
      OnboardingService.instance.preloadAndCache();
    }
    _navigateToNext();
  }

  void _initAnimations() {
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    logoScaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Curves.easeIn,
      ),
    );

    contentFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(0.25, 0.95, curve: Curves.easeIn),
      ),
    );

    contentSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(0.25, 0.95, curve: Curves.easeOutCubic),
      ),
    );

    animationController.forward();
  }

  Timer? _navigationTimer;

  // Show splash for roughly 1–1.5 seconds while app initializes
  void _navigateToNext() {
    _navigationTimer = Timer(const Duration(milliseconds: 1350), () {
      final token = fn_cfg.getBox.read(fn_cfg.USER_TOKEN)?.toString().trim();
      if (token != null && token.isNotEmpty) {
        Get.offAllNamed(Routes.HOME);
      } else {
        Get.offNamed(Routes.LANGUAGE_SELECTION);
      }
    });
  }

  @override
  void onClose() {
    _navigationTimer?.cancel();
    animationController.dispose();
    super.onClose();
  }
}
