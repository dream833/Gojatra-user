import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../home/controllers/home_controller.dart';
import '../views/widgets/photo_picker_sheet.dart';

class EditProfileController extends GetxController {
  final RxString name = ''.obs;
  final RxString phone = ''.obs;
  final RxString email = ''.obs;
  final RxString profileImagePath = ''.obs;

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

  void saveProfile() {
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

    name.value = newName;
    phone.value = newPhone;
    email.value = newEmail;

    // Sync with HomeController userName
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().userName.value = newName;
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
  }
}
