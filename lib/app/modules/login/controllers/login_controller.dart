import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/app_config.dart';
import 'package:gojtrauser/app/data/functions/app_config.dart' as fn_cfg;
import 'package:gojtrauser/app/data/functions/my_dio.dart';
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

  // Send OTP via /app/api/user/auth/check_user
  Future<void> sendOtpCode() async {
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

    final res = await dioPost(
      endUrl: fn_cfg.CHECK_USER_URL,
      isJson: true,
      data: {'phone': phone},
    );

    isSendingCode.value = false;
    spinnerRotationController.stop();
    _delayTextTimer?.cancel();

    final body = res.data;
    if (res.statusCode == 200 && body is Map && body['success'] == true) {
      final data = body['data'] as Map? ?? {};
      final devOtp = data['otp']?.toString() ?? '';
      final isRegistered = data['is_registered'] == true;

      Get.toNamed(
        Routes.OTP,
        arguments: {
          'phone': phone,
          'dialCode': selectedCountry.value.dialCode,
          'formatted': '${selectedCountry.value.dialCode} $phone',
          'devOtp': devOtp,
          'isRegistered': isRegistered,
        },
      );
    } else {
      final msg = (body is Map ? body['message']?.toString() : null) ??
          'Could not send OTP. Please try again.';
      AppConfig.showError(title: 'Failed to Send Code', message: msg);
    }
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
