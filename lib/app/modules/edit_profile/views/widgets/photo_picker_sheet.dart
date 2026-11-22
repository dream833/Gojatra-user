import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/edit_profile_controller.dart';

class PhotoPickerSheet extends GetView<EditProfileController> {
  const PhotoPickerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 24.r,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44.w,
                height: 4.5.h,
                decoration: BoxDecoration(
                  color: AppColors.warmBeige,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
            SizedBox(height: 18.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Profile Photo',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.nearBlack,
                  ),
                ),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: BoxDecoration(
                      color: AppColors.warmBeige.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, size: 18.sp, color: AppColors.nearBlack),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),
            _buildOptionTile(
              icon: Iconsax.gallery,
              title: 'Choose from Gallery',
              subtitle: 'Select an existing image from your photo album',
              onTap: () => controller.pickImageFromGallery(),
            ),
            SizedBox(height: 12.h),
            _buildOptionTile(
              icon: Iconsax.camera,
              title: 'Take a Photo',
              subtitle: 'Open camera and capture a new picture',
              onTap: () => controller.pickImageFromCamera(),
            ),
            Obx(() {
              if (controller.profileImagePath.value.isNotEmpty) {
                return Column(
                  children: [
                    SizedBox(height: 12.h),
                    _buildOptionTile(
                      icon: Iconsax.trash,
                      title: 'Remove Photo',
                      subtitle: 'Revert to default initial avatar',
                      isDestructive: true,
                      onTap: () => controller.removePhoto(),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            }),
            SizedBox(height: 10.h),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final iconColor = isDestructive ? Colors.red.shade700 : AppColors.deepForestGreen;
    final bgColor = isDestructive
        ? Colors.red.shade50
        : AppColors.deepForestGreen.withOpacity(0.1);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.warmIvory,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isDestructive ? Colors.red.shade200 : AppColors.warmBeige.withOpacity(0.8),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: iconColor, size: 22.sp),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      color: isDestructive ? Colors.red.shade700 : AppColors.nearBlack,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12.sp,
                      color: AppColors.softSlate,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.softSlate, size: 20.sp),
          ],
        ),
      ),
    );
  }
}
