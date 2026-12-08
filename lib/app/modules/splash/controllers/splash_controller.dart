import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:gojtrauser/app/data/function/dio_function/app_config.dart';
import 'package:gojtrauser/app/data/function/dio_function/my_dio.dart';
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
    _requestLocationPermission();
    _navigateToNext();
  }

  Future<void> _requestLocationPermission() async {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (isTest) return;
    try {
      final status = await Permission.location.status;
      if (!status.isGranted) {
        await Permission.location.request();
      }
    } catch (_) {}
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
    _navigationTimer = Timer(const Duration(milliseconds: 1350), () async {
      final isLoggedIn = getBox.read(IS_USER_LOGGED_IN) == true;
      final token = (getBox.read(USER_TOKEN) ?? '').toString();
      if (isLoggedIn && token.isNotEmpty) {
        final response = await dioPost(
          endUrl: 'user/auth/refresh',
          isJson: true,
        );
        final body = response.data;
        if (response.statusCode == 200 && body is Map && body['success'] == true) {
          final data = body['data'] is Map ? body['data'] as Map : {};
          final newToken = data['token']?.toString() ?? '';
          if (newToken.isNotEmpty) {
            getBox.write(USER_TOKEN, newToken);
          }
          Get.offAllNamed(Routes.HOME);
        } else if (response.statusCode == 401) {
          getBox.remove(USER_TOKEN);
          getBox.write(IS_USER_LOGGED_IN, false);
          Get.offAllNamed(Routes.LOGIN);
        } else {
          Get.offAllNamed(Routes.HOME);
        }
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
