import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/app_typography.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../controllers/register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _showExitDialog(context);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 48.h),

              Text(
                'COMPLETE PROFILE',
                style: AppTypography.welcomeLabel(color: AppColors.textSecondary),
              ),
              SizedBox(height: 12.h),

              Text(
                'Create your account',
                style: AppTypography.mainHeadline(color: AppColors.textPrimary),
              ),
              SizedBox(height: 12.h),

              Text(
                'Verified number: ${controller.formattedPhone}',
                style: AppTypography.supportingCopy(color: AppColors.textSecondary),
              ),
              SizedBox(height: 32.h),

              _buildField(
                label: 'Full Name',
                hint: 'SBS',
                textController: controller.nameController,
                keyboardType: TextInputType.name,
                icon: Iconsax.user,
              ),
              SizedBox(height: 18.h),

              _buildField(
                label: 'Email Address',
                hint: 'sbs@example.com',
                textController: controller.emailController,
                keyboardType: TextInputType.emailAddress,
                icon: Iconsax.sms,
              ),
              SizedBox(height: 18.h),

              _buildField(
                label: 'Emergency Contact (Optional)',
                hint: '10-digit mobile number',
                textController: controller.emergencyContactController,
                keyboardType: TextInputType.phone,
                icon: Iconsax.call,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
              ),
              SizedBox(height: 36.h),

              Obx(() {
                final loading = controller.isSubmitting.value;
                return SizedBox(
                  width: double.infinity,
                  height: 56.h,
                  child: ElevatedButton(
                    onPressed: loading ? null : controller.registerUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          AppColors.primary.withOpacity(0.6),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    child: loading
                        ? SizedBox(
                            width: 22.w,
                            height: 22.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Create Account',
                            style: AppTypography.buttonText(color: Colors.white),
                          ),
                  ),
                );
              }),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    ),
    );
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Exit App?',
          style: AppTypography.bodyText(color: AppColors.textPrimary).copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 18.sp,
          ),
        ),
        content: Text(
          'Are you sure you want to exit?',
          style: AppTypography.supportingCopy(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: AppTypography.bodyText(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              SystemNavigator.pop();
            },
            child: Text(
              'Exit',
              style: AppTypography.bodyText(color: AppColors.primary).copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController textController,
    required TextInputType keyboardType,
    required IconData icon,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodyText(color: AppColors.textPrimary).copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 14.sp,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          height: 58.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: const Color(0xFFE5E0D4), width: 1.2),
          ),
          child: TextField(
            controller: textController,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            style: AppTypography.inputText(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTypography.inputText(
                color: AppColors.textSecondary.withOpacity(0.5),
              ),
              prefixIcon: Icon(icon, size: 20.sp, color: AppColors.textSecondary),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16.h,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
