import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.nearBlack, size: 20.sp),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Edit Profile',
          style: TextStyle(
                        fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.nearBlack,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: Column(
                  children: [
                    _buildAvatarSection(),
                    SizedBox(height: 24.h),
                    _buildFormCard(),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
            _buildBottomSaveBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarSection() {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Obx(() {
                final path = controller.profileImagePath.value;
                final photoUrl = controller.profilePhotoUrl.value.trim();
                final initial = controller.name.value.isNotEmpty
                    ? controller.name.value[0].toUpperCase()
                    : 'S';

                if (path.isNotEmpty && File(path).existsSync()) {
                  return Container(
                    width: 104.r,
                    height: 104.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.deepForestGreen, width: 2.5),
                      image: DecorationImage(
                        image: FileImage(File(path)),
                        fit: BoxFit.cover,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 16.r,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  );
                }

                if (photoUrl.isNotEmpty && photoUrl.startsWith('http')) {
                  return Container(
                    width: 104.r,
                    height: 104.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.deepForestGreen,
                      border: Border.all(color: AppColors.deepForestGreen, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 16.r,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.network(
                        photoUrl,
                        width: 104.r,
                        height: 104.r,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Center(
                          child: Text(
                            initial,
                            style: TextStyle(
                              fontSize: 42.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return Container(
                  width: 104.r,
                  height: 104.r,
                  decoration: BoxDecoration(
                    color: AppColors.deepForestGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.warmBeige, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.deepForestGreen.withOpacity(0.2),
                        blurRadius: 16.r,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: TextStyle(
                                            fontSize: 42.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                );
              }),
              Positioned(
                bottom: 2,
                right: 2,
                child: GestureDetector(
                  onTap: () => controller.openPhotoOptionsSheet(),
                  child: Container(
                    padding: EdgeInsets.all(8.r),
                    decoration: BoxDecoration(
                      color: AppColors.deepForestGreen,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 8.r,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(Iconsax.camera, color: Colors.white, size: 16.sp),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          TextButton.icon(
            onPressed: () => controller.openPhotoOptionsSheet(),
            icon: Icon(Iconsax.gallery, color: AppColors.deepForestGreen, size: 16.sp),
            label: Text(
              'Change Profile Picture',
              style: TextStyle(
                                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.deepForestGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 12.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Details',
            style: TextStyle(
                            fontSize: 14.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.nearBlack,
            ),
          ),
          SizedBox(height: 16.h),
          _buildInput(
            controller: controller.nameController,
            label: 'Full Name',
            icon: Iconsax.user,
            hint: 'Enter your name',
          ),
          SizedBox(height: 16.h),
          _buildInput(
            controller: controller.phoneController,
            label: 'Phone Number',
            icon: Iconsax.call,
            hint: '+91 98765 43210',
            keyboardType: TextInputType.phone,
          ),
          SizedBox(height: 16.h),
          _buildInput(
            controller: controller.emailController,
            label: 'Email Address',
            icon: Iconsax.sms,
            hint: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
                        fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.softSlate,
          ),
        ),
        SizedBox(height: 6.h),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(
                        fontSize: 14.5.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.nearBlack,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
                            fontSize: 13.5.sp,
              color: AppColors.softSlate.withOpacity(0.6),
            ),
            prefixIcon: Icon(icon, color: AppColors.deepForestGreen, size: 20.sp),
            filled: true,
            fillColor: AppColors.warmIvory,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: BorderSide(color: AppColors.warmBeige.withOpacity(0.8)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: BorderSide(color: AppColors.warmBeige.withOpacity(0.8)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: const BorderSide(color: AppColors.deepForestGreen, width: 1.6),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSaveBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        border: Border(top: BorderSide(color: AppColors.warmBeige.withOpacity(0.8))),
      ),
      child: Obx(
        () => ElevatedButton(
          onPressed: controller.isSaving.value ? null : () => controller.saveProfile(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.deepForestGreen,
            minimumSize: Size(double.infinity, 52.h),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
            elevation: 0,
          ),
          child: controller.isSaving.value
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  'Save Changes',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}
