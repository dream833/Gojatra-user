import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/app_config.dart';
import '../../../routes/app_pages.dart';

class OtpController extends GetxController {
  final formattedPhone = '+91 98765 43210'.obs;
  final phoneNumber = '9876543210'.obs;

  // 4-digit PIN controllers and focus nodes
  final List<TextEditingController> digitControllers =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(4, (_) => FocusNode());

  final isVerifying = false.obs;
  final resendSeconds = 30.obs;
  final canResend = false.obs;

  Timer? _countdownTimer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      if (args['formatted'] != null) {
        formattedPhone.value = args['formatted'].toString();
      }
      if (args['phone'] != null) {
        phoneNumber.value = args['phone'].toString();
      }
    }

    _startResendTimer();
  }

  void _startResendTimer() {
    resendSeconds.value = 30;
    canResend.value = false;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSeconds.value > 0) {
        resendSeconds.value--;
      } else {
        canResend.value = true;
        timer.cancel();
      }
    });
  }

  void onDigitChanged(int index, String value) {
    if (value.isNotEmpty) {
      if (index < 3) {
        focusNodes[index + 1].requestFocus();
      } else {
        focusNodes[index].unfocus();
        // Automatically verify when all 4 digits are entered
        verifyOtp();
      }
    } else {
      if (index > 0) {
        focusNodes[index - 1].requestFocus();
      }
    }
  }

  String get currentCode {
    return digitControllers.map((c) => c.text).join();
  }

  void resendOtp() {
    if (!canResend.value) return;

    for (var c in digitControllers) {
      c.clear();
    }
    focusNodes[0].requestFocus();
    _startResendTimer();

    AppConfig.showSuccess(
      title: 'Code Resent',
      message: 'A new 4-digit verification code was sent to ${formattedPhone.value}',
    );
  }

  Future<void> verifyOtp() async {
    final code = currentCode;
    if (code.length < 4) {
      AppConfig.showError(
        title: 'Incomplete Code',
        message: 'Please enter all 4 digits of your verification code.',
      );
      return;
    }

    isVerifying.value = true;
    await Future.delayed(const Duration(milliseconds: 650));
    isVerifying.value = false;

    // Transition successfully into Home
    Get.offAllNamed(Routes.HOME);
  }

  @override
  void onClose() {
    _countdownTimer?.cancel();
    for (var c in digitControllers) {
      c.dispose();
    }
    for (var f in focusNodes) {
      f.dispose();
    }
    super.onClose();
  }
}
