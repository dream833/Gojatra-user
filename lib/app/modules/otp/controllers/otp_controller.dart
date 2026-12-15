import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/app_config.dart';
import 'package:gojtrauser/app/data/functions/app_config.dart' as fn_cfg;
import 'package:gojtrauser/app/data/functions/my_dio.dart';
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
  final devOtpHint = ''.obs;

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
      if (args['devOtp'] != null && args['devOtp'].toString().isNotEmpty) {
        devOtpHint.value = args['devOtp'].toString();
      }
    }

    _startResendTimer();

    if (devOtpHint.value.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 350), () {
        AppConfig.showInfo(
          title: 'Dev OTP',
          message: 'Your verification code is ${devOtpHint.value}',
          duration: const Duration(seconds: 5),
        );
      });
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

    final res = await dioPost(
      endUrl: fn_cfg.RESEND_OTP_URL,
      isJson: true,
      data: {'phone': phoneNumber.value},
    );

    final body = res.data;
    if (res.statusCode == 200 && body is Map && body['success'] == true) {
      final newOtp = body['data'] is Map ? body['data']['otp']?.toString() : null;
      if (newOtp != null && newOtp.isNotEmpty) {
        devOtpHint.value = newOtp;
      }
      AppConfig.showSuccess(
        title: 'Code Resent',
        message: newOtp != null && newOtp.isNotEmpty
            ? 'New code ($newOtp) sent to ${formattedPhone.value}'
            : 'A new 4-digit verification code was sent to ${formattedPhone.value}',
      );
    } else {
      final msg = (body is Map ? body['message']?.toString() : null) ??
          'Failed to resend OTP.';
      AppConfig.showError(title: 'Resend Failed', message: msg);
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
    final res = await dioPost(
      endUrl: fn_cfg.VERIFY_OTP_URL,
      isJson: true,
      data: {
        'phone': phoneNumber.value,
        'otp': code,
      },
    );
    isVerifying.value = false;

    final body = res.data;
    if (res.statusCode == 200 && body is Map && body['success'] == true) {
      final data = body['data'] as Map? ?? {};
      final isRegistered = data['is_registered'] == true;
      final token = data['token']?.toString() ?? '';

      if (isRegistered && token.isNotEmpty) {
        await fn_cfg.getBox.write(fn_cfg.USER_TOKEN, token);
        if (data['user'] != null) {
          await fn_cfg.getBox.write(fn_cfg.USER_DATA, data['user']);
        }
        Get.offAllNamed(Routes.HOME);
      } else {
        // New user: phone verified -> proceed to registration
        Get.toNamed(
          Routes.REGISTER,
          arguments: {
            'phone': phoneNumber.value,
            'otp': code,
          },
        );
      }
    } else {
      final msg = (body is Map ? body['message']?.toString() : null) ??
          'Invalid or expired OTP. Please try again.';
      AppConfig.showError(title: 'Verification Failed', message: msg);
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
