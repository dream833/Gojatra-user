import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/function/dio_function/app_config.dart';
import 'package:gojtrauser/app/data/function/dio_function/my_dio.dart';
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

  // Send OTP via check_user API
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

    final response = await dioPost(
      endUrl: 'user/auth/check_user',
      data: {'phone': phone},
      isJson: true,
    );

    isSendingCode.value = false;
    spinnerRotationController.stop();
    _delayTextTimer?.cancel();

    final body = response.data;
    if (response.statusCode == 200 && body is Map && body['success'] == true) {
      final data = body['data'] is Map ? body['data'] as Map : {};
      final otp = data['otp']?.toString() ?? '';
      final isRegistered = data['is_registered'] == true;

      Get.toNamed(
        isRegistered ? Routes.OTP : Routes.REGISTER,
        arguments: {
          'phone': phone,
          'dialCode': selectedCountry.value.dialCode,
          'formatted': '${selectedCountry.value.dialCode} $phone',
          'is_registered': isRegistered,
          'otp': otp,
        },
      );

      if (otp.isNotEmpty) {
        AppConfig.showSuccess(
          title: 'Dev OTP',
          message: 'Your OTP is $otp',
        );
      }
    } else {
      final msg = (body is Map && body['message'] != null)
          ? body['message'].toString()
          : 'Failed to send OTP. Please try again.';
      AppConfig.showError(
        title: 'Error',
        message: msg,
      );
    }
  }

  @override
  void onClose() {
    _delayTextTimer?.cancel();
    spinnerRotationController.dispose();
    phoneFocusNode.dispose();
    phoneController.dispose();
    super.onClose();
  }
}
