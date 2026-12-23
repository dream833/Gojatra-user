import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:gojtrauser/app/data/functions/app_config.dart' as fn_cfg;
import '../../home/controllers/home_controller.dart';
import '../views/widgets/photo_picker_sheet.dart';

class EditProfileController extends GetxController {
  final RxString name = ''.obs;
  final RxString phone = ''.obs;
  final RxString email = ''.obs;
  final RxString profileImagePath = ''.obs;
  final RxString profilePhotoUrl = ''.obs;
  final RxBool isSaving = false.obs;

  final ImagePicker _picker = ImagePicker();

  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final TextEditingController emailController;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<HomeController>()) {
      final homeCtrl = Get.find<HomeController>();
      if (homeCtrl.userName.value.isNotEmpty) {
        name.value = homeCtrl.userName.value;
      }
      if (homeCtrl.formattedUserPhone.isNotEmpty) {
        phone.value = homeCtrl.formattedUserPhone;
      } else if (homeCtrl.userPhone.value.isNotEmpty) {
        phone.value = homeCtrl.userPhone.value;
      }
      if (homeCtrl.userEmail.value.isNotEmpty) {
        email.value = homeCtrl.userEmail.value;
      }
      if (homeCtrl.userPhotoUrl.value.isNotEmpty) {
        profilePhotoUrl.value = homeCtrl.userPhotoUrl.value;
      }
    }
    nameController = TextEditingController(text: name.value);
    phoneController = TextEditingController(text: phone.value);
    emailController = TextEditingController(text: email.value);
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.onClose();
  }

  void openPhotoOptionsSheet() {
    Get.bottomSheet(
      const PhotoPickerSheet(),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  Future<void> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image != null) {
        profileImagePath.value = image.path;
        Get.back(); // close sheet
        Get.snackbar(
          'Photo Updated',
          'Profile picture selected from gallery.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFF075B30),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 14,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Upload Failed',
        'Could not pick image: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  Future<void> pickImageFromCamera() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (photo != null) {
        profileImagePath.value = photo.path;
        Get.back(); // close sheet
        Get.snackbar(
          'Photo Captured',
          'New profile picture captured.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFF075B30),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 14,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Camera Error',
        'Could not capture photo: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  void removePhoto() {
    profileImagePath.value = '';
    profilePhotoUrl.value = '';
    Get.back();
    Get.snackbar(
      'Photo Removed',
      'Profile picture reverted to default avatar.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF171A18),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> saveProfile() async {
    if (isSaving.value) return;
    final newName = nameController.text.trim();
    final newPhone = phoneController.text.trim();
    final newEmail = emailController.text.trim();

    if (newName.isEmpty) {
      Get.snackbar(
        'Name Required',
        'Please enter your full name.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    if (newPhone.isEmpty) {
      Get.snackbar(
        'Phone Number Required',
        'Please provide a valid phone number.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    isSaving.value = true;
    try {
      final token = fn_cfg.getBox.read(fn_cfg.USER_TOKEN)?.toString() ?? '';
      if (token.isNotEmpty) {
        final uri = Uri.parse('${fn_cfg.BASE_URL}/app/api/user/auth/profile');
        http.Response res;
        if (profileImagePath.value.isNotEmpty) {
          final req = http.MultipartRequest('POST', uri)
            ..headers['Authorization'] = 'Bearer $token'
            ..headers['Accept'] = 'application/json'
            ..fields['name'] = newName;
          if (newEmail.isNotEmpty) req.fields['email'] = newEmail;
          req.files.add(
            await http.MultipartFile.fromPath('photo', profileImagePath.value),
          );
          final streamed = await req.send().timeout(const Duration(seconds: 20));
          res = await http.Response.fromStream(streamed);
        } else {
          final bodyMap = <String, dynamic>{'name': newName};
          bodyMap['email'] = newEmail;
          if (profilePhotoUrl.value.isEmpty) {
            bodyMap['profile_photo'] = '';
          }
          res = await http
              .put(
                uri,
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                  'Authorization': 'Bearer $token',
                },
                body: jsonEncode(bodyMap),
              )
              .timeout(const Duration(seconds: 12));
        }

        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic> && decoded['success'] == true) {
          final d = decoded['data'];
          if (d is Map<String, dynamic>) {
            fn_cfg.getBox.write(fn_cfg.USER_DATA, d);
            final uploadedUrl = (d['profile_photo'] ?? '').toString().trim();
            profilePhotoUrl.value = uploadedUrl;
            if (Get.isRegistered<HomeController>()) {
              final homeCtrl = Get.find<HomeController>();
              homeCtrl.userName.value = newName;
              homeCtrl.userEmail.value = newEmail;
              homeCtrl.userPhotoUrl.value = uploadedUrl;
            }
          }
        } else {
          final errMsg = decoded is Map
              ? (decoded['message'] ?? 'Could not update profile').toString()
              : 'Could not update profile';
          Get.snackbar(
            'Update Failed',
            errMsg,
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red.shade700,
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
          );
          return;
        }
      }

      name.value = newName;
      phone.value = newPhone;
      email.value = newEmail;

      if (Get.isRegistered<HomeController>()) {
        final homeCtrl = Get.find<HomeController>();
        homeCtrl.userName.value = newName;
        homeCtrl.userEmail.value = newEmail;
      }

      Get.back(); // return to Profile tab

      Get.snackbar(
        'Profile Updated',
        'Your profile changes have been saved successfully.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFF075B30),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save profile: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isSaving.value = false;
    }
  }
}
