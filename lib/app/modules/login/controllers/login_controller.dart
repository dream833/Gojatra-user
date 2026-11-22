import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/app_config.dart';
import '../../../routes/app_pages.dart';
import '../models/country_code_model.dart';

class LoginController extends GetxController with GetSingleTickerProviderStateMixin {
  // Step tracker: false = Welcome Screen, true = Mobile Number Screen
  final isPhoneInputStep = false.obs;

  // Phone input controller and focus node
  final phoneController = TextEditingController();
  final phoneFocusNode = FocusNode();

  // Selected Country
  final selectedCountry = const CountryCodeModel(
    code: 'IN',
    dialCode: '+91',
    flag: '🇮🇳',
    name: 'India',
  ).obs;

  // Sending code & loading modal states
  final isSendingCode = false.obs;
  final loadingTitle = 'Sending your code'.obs;
  final loadingSubtitle = 'This will only take a moment.'.obs;

  // 1.2-second rotating green ring controller managed directly by GetX
  late final AnimationController spinnerRotationController;

  Timer? _delayTextTimer;
  Timer? _sendCodeTimer;

  @override
  void onInit() {
    super.onInit();
    spinnerRotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  // Switch to Phone Number Input Screen
  void goToPhoneInput() {
    isPhoneInputStep.value = true;
    Future.delayed(const Duration(milliseconds: 300), () {
      phoneFocusNode.requestFocus();
    });
  }

  // Go back to Welcome Screen
  void backToWelcome() {
    isPhoneInputStep.value = false;
  }

  // Send OTP
  void sendOtpCode() {
    final phone = phoneController.text.trim().replaceAll(RegExp(r'\D'), '');
    if (phone.length != 10) {
      AppConfig.showError(
        title: 'Invalid Mobile Number',
        message: 'Please enter a valid 10-digit mobile number.',
      );
      return;
    }

    // Reset loading state and start spinner rotation in controller
    isSendingCode.value = true;
    loadingTitle.value = 'Sending your code';
    loadingSubtitle.value = 'This will only take a moment.';
    spinnerRotationController.repeat();

    // If request takes longer than 3 seconds, update title text
    _delayTextTimer?.cancel();
    _delayTextTimer = Timer(const Duration(seconds: 3), () {
      if (isSendingCode.value) {
        loadingTitle.value = 'Still working—thanks for waiting.';
      }
    });

    // Simulate OTP network dispatch (~3.4 seconds to demonstrate both states)
    _sendCodeTimer?.cancel();
    _sendCodeTimer = Timer(const Duration(milliseconds: 3400), () {
      isSendingCode.value = false;
      spinnerRotationController.stop();
      _delayTextTimer?.cancel();

      // Navigate to OTP Verification View
      Get.toNamed(
        Routes.OTP,
        arguments: {
          'phone': phone,
          'dialCode': selectedCountry.value.dialCode,
          'formatted': '${selectedCountry.value.dialCode} $phone',
        },
      );
    });
  }

  @override
  void onClose() {
    _delayTextTimer?.cancel();
    _sendCodeTimer?.cancel();
    spinnerRotationController.dispose();
    phoneFocusNode.dispose();
    phoneController.dispose();
    super.onClose();
  }
}
