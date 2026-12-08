import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/function/dio_function/app_config.dart';
import 'package:gojtrauser/app/data/function/dio_function/my_dio.dart';
import '../../../routes/app_pages.dart';

class RegisterController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final emergencyContactController = TextEditingController();

  final isSubmitting = false.obs;

  late final String phone;
  late final String otp;
  late final String formattedPhone;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      phone = args['phone']?.toString() ?? '';
      otp = args['otp']?.toString() ?? '';
      formattedPhone = args['formatted']?.toString() ?? phone;
    } else {
      phone = '';
      otp = '';
      formattedPhone = '';
    }
  }

  Future<void> registerUser() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final emergencyContact =
        emergencyContactController.text.trim().replaceAll(RegExp(r'\D'), '');

    if (name.isEmpty) {
      AppConfig.showError(
        title: 'Name Required',
        message: 'Please enter your full name.',
      );
      return;
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) {
      AppConfig.showError(
        title: 'Invalid Email',
        message: 'Please enter a valid email address.',
      );
      return;
    }

    isSubmitting.value = true;
    final payload = <String, dynamic>{
      'name': name,
      'email': email,
      'phone': phone,
      'otp': otp,
    };
    if (emergencyContact.isNotEmpty) {
      payload['emergency_contact'] = emergencyContact;
    }

    final response = await dioPost(
      endUrl: 'user/auth/register',
      data: payload,
      isJson: true,
    );
    isSubmitting.value = false;

    final body = response.data;
    if ((response.statusCode == 201 || response.statusCode == 200) &&
        body is Map &&
        body['success'] == true) {
      final data = body['data'] is Map ? body['data'] as Map : {};
      final token = data['token']?.toString() ?? '';
      final user = data['user'] is Map ? data['user'] as Map : {};

      getBox.write(USER_TOKEN, token);
      getBox.write(IS_USER_LOGGED_IN, true);
      if (user['id'] != null) getBox.write(USER_ID, user['id']);
      if (user['name'] != null) getBox.write(USER_NAME, user['name'].toString());
      if (user['email'] != null) getBox.write(USER_EMAIL, user['email'].toString());
      if (user['phone'] != null) getBox.write(USER_PHONE, user['phone'].toString());

      AppConfig.showSuccess(
        title: 'Welcome!',
        message: body['message']?.toString() ?? 'Registration successful.',
      );
      Get.offAllNamed(Routes.HOME);
    } else {
      final msg = (body is Map && body['message'] != null)
          ? body['message'].toString()
          : 'Registration failed. Please try again.';
      AppConfig.showError(
        title: 'Registration Failed',
        message: msg,
      );
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    emergencyContactController.dispose();
    super.onClose();
  }
}
