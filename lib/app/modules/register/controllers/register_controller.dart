import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/app_config.dart';
import 'package:gojtrauser/app/data/functions/app_config.dart' as fn_cfg;
import 'package:gojtrauser/app/data/functions/my_dio.dart';
import '../../../routes/app_pages.dart';

class RegisterController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final emergencyController = TextEditingController();

  final phoneNumber = ''.obs;
  final otpCode = ''.obs;
  final isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      phoneNumber.value = (args['phone'] ?? '').toString();
      otpCode.value = (args['otp'] ?? '').toString();
    }
  }

  Future<void> submitRegistration() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final emergency = emergencyController.text.trim();

    if (name.length < 2) {
      AppConfig.showError(
        title: 'Invalid Name',
        message: 'Please enter your full name.',
      );
      return;
    }
    if (!GetUtils.isEmail(email)) {
      AppConfig.showError(
        title: 'Invalid Email',
        message: 'Please enter a valid email address.',
      );
      return;
    }

    isSubmitting.value = true;
    final res = await dioPost(
      endUrl: fn_cfg.REGISTER_URL,
      isJson: true,
      data: {
        'name': name,
        'email': email,
        'phone': phoneNumber.value,
        'otp': otpCode.value,
        if (emergency.isNotEmpty) 'emergency_contact': emergency,
      },
    );
    isSubmitting.value = false;

    final body = res.data;
    final isOk =
        (res.statusCode == 200 || res.statusCode == 201) &&
        body is Map &&
        body['success'] == true;

    if (isOk) {
      final data = body['data'] as Map? ?? {};
      final token = data['token']?.toString() ?? '';
      if (token.isNotEmpty) {
        await fn_cfg.getBox.write(fn_cfg.USER_TOKEN, token);
      }
      if (data['user'] != null) {
        await fn_cfg.getBox.write(fn_cfg.USER_DATA, data['user']);
      }
      AppConfig.showSuccess(
        title: 'Welcome to Go Jatra',
        message: body['message']?.toString() ?? 'Registration successful!',
      );
      Get.offAllNamed(Routes.HOME);
    } else {
      final msg = (body is Map ? body['message']?.toString() : null) ??
          'Registration failed. Please try again.';
      AppConfig.showError(title: 'Registration Failed', message: msg);
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    emergencyController.dispose();
    super.onClose();
  }
}
