import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/app_typography.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/config/appimages.dart';
import '../controllers/register_controller.dart';

/// New User Registration View (after OTP verification when is_registered == false)
/// Strictly 100% GetView (< 500 lines).
class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final topSpacer = screenHeight < 720 ? 185.h : 230.h;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: Image.asset(AppImages.loginWelcomeBg, fit: BoxFit.cover),
            ),
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    SizedBox(height: 16.h),
                    SizedBox(
                      height: 48.h,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: GestureDetector(
                              onTap: () => Get.back(),
                              behavior: HitTestBehavior.opaque,
                              child: SizedBox(
                                width: 44.w,
                                height: 48.h,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Icon(
                                    Iconsax.arrow_left,
                                    size: 24.sp,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                AppImages.logoMark,
                                width: 42.w,
                                height: 24.h,
                                fit: BoxFit.contain,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'GO JATRA',
                                style: AppTypography.logoWordmark(
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: topSpacer),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 20.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(22.r),
                        border: Border.all(color: Colors.white, width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 20.r,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CREATE ACCOUNT',
                            style: AppTypography.welcomeLabel(
                              color: AppColors.primaryDark,
                            ).copyWith(fontSize: 10.5.sp, letterSpacing: 1.5),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Complete your profile',
                            style: AppTypography.mainHeadline(
                              color: AppColors.nearBlack,
                            ).copyWith(fontSize: 21.sp),
                          ),
                          Obx(() {
                            if (controller.phoneNumber.value.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: EdgeInsets.only(top: 5.h),
                              child: Row(
                                children: [
                                  Icon(
                                    Iconsax.verify5,
                                    size: 14.sp,
                                    color: AppColors.freshGreen,
                                  ),
                                  SizedBox(width: 5.w),
                                  Text(
                                    '+91 ${controller.phoneNumber.value} • Verified',
                                    style: AppTypography.cardDetails(
                                      color: AppColors.deepForestGreen,
                                      fontSize: 12.sp,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            );
                          }),
                          SizedBox(height: 14.h),
                          _buildField(
                            controller: controller.nameController,
                            hint: 'Full Name',
                            icon: Iconsax.user,
                          ),
                          SizedBox(height: 10.h),
                          _buildField(
                            controller: controller.emailController,
                            hint: 'Email Address',
                            icon: Iconsax.sms,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          SizedBox(height: 10.h),
                          _buildField(
                            controller: controller.emergencyController,
                            hint: 'Emergency Contact (Optional)',
                            icon: Iconsax.call,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          Obx(() {
                            final busy = controller.isSubmitting.value;
                            return GestureDetector(
                              onTap: busy
                                  ? null
                                  : () => controller.submitRegistration(),
                              child: Container(
                                width: double.infinity,
                                height: 48.h,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(24.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.22),
                                      blurRadius: 14.r,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: busy
                                      ? SizedBox(
                                          width: 20.w,
                                          height: 20.w,
                                          child:
                                              const CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                valueColor:
                                                    AlwaysStoppedAnimation(
                                                      Colors.white,
                                                    ),
                                              ),
                                        )
                                      : Text(
                                          'Create Account & Continue',
                                          style: AppTypography.buttonText(
                                            color: Colors.white,
                                          ).copyWith(fontSize: 14.5.sp),
                                        ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Container(
      height: 46.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.warmBeige, width: 1.1),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17.sp, color: AppColors.primary),
          SizedBox(width: 10.w),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              style: AppTypography.inputText(color: AppColors.nearBlack)
                  .copyWith(fontSize: 13.5.sp),
              decoration: InputDecoration(
                hintText: hint,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                hintStyle: AppTypography.cardDetails(
                  color: AppColors.textMuted,
                  fontSize: 14.sp,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
