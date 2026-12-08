import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/function/dio_function/app_config.dart';
import 'package:gojtrauser/app/data/function/dio_function/my_dio.dart';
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
      final devOtp = args['otp']?.toString().trim() ?? '';
      _fillOtpDigits(devOtp);
    }

    _startResendTimer();
  }

  void _fillOtpDigits(String otp) {
    if (otp.length == 4) {
      for (int i = 0; i < 4; i++) {
        digitControllers[i].text = otp[i];
      }
    }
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

  Future<void> resendOtp() async {
    if (!canResend.value) return;

    for (var c in digitControllers) {
      c.clear();
    }
    focusNodes[0].requestFocus();
    _startResendTimer();

    final response = await dioPost(
      endUrl: 'user/auth/check_user',
      data: {'phone': phoneNumber.value},
      isJson: true,
    );

    final body = response.data;
    if (response.statusCode == 200 && body is Map && body['success'] == true) {
      final data = body['data'] is Map ? body['data'] as Map : {};
      final otp = data['otp']?.toString().trim() ?? '';
      _fillOtpDigits(otp);
      AppConfig.showSuccess(
        title: 'Code Resent',
        message: otp.isNotEmpty
            ? 'Your new Dev OTP is $otp'
            : 'A new 4-digit verification code was sent to ${formattedPhone.value}',
      );
    } else {
      final msg = (body is Map && body['message'] != null)
          ? body['message'].toString()
          : 'Failed to resend code.';
      AppConfig.showError(title: 'Error', message: msg);
    }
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
    final response = await dioPost(
      endUrl: 'user/auth/verify_otp',
      data: {
        'phone': phoneNumber.value,
        'otp': code,
      },
      isJson: true,
    );
    isVerifying.value = false;

    final body = response.data;
    if (response.statusCode == 200 && body is Map && body['success'] == true) {
      final data = body['data'] is Map ? body['data'] as Map : {};
      final isRegistered = data['is_registered'] == true;

      if (isRegistered) {
        final token = data['token']?.toString() ?? '';
        final user = data['user'] is Map ? data['user'] as Map : {};
        getBox.write(USER_TOKEN, token);
        getBox.write(IS_USER_LOGGED_IN, true);
        if (user['id'] != null) getBox.write(USER_ID, user['id']);
        if (user['name'] != null) getBox.write(USER_NAME, user['name'].toString());
        if (user['email'] != null) getBox.write(USER_EMAIL, user['email'].toString());
        if (user['phone'] != null) getBox.write(USER_PHONE, user['phone'].toString());

        Get.offAllNamed(Routes.HOME);
      } else {
        Get.toNamed(
          Routes.REGISTER,
          arguments: {
            'phone': phoneNumber.value,
            'otp': code,
            'formatted': formattedPhone.value,
          },
        );
      }
    } else {
      final msg = (body is Map && body['message'] != null)
          ? body['message'].toString()
          : 'Invalid or expired OTP.';
      AppConfig.showError(
        title: 'Verification Failed',
        message: msg,
      );
    }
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
