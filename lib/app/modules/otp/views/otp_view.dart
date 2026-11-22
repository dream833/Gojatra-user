import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/app_typography.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/config/appimages.dart';
import '../controllers/otp_controller.dart';

class OtpView extends GetView<OtpController> {
  const OtpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // Warm ivory #F8F6F0
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 24.w), // Screen padding: 24 px
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header top: 24 px from safe area
              SizedBox(height: 24.h),

              // Header height: 48 px (Back arrow + Centered Logo)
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
                        child: Container(
                          width: 44.w,
                          height: 48.h,
                          alignment: Alignment.centerLeft,
                          child: Icon(
                            Iconsax.arrow_left,
                            size: 24.sp,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    _buildBrandHeader(),
                  ],
                ),
              ),

              // Header to content area: 64 px (multiples of 8)
              SizedBox(height: 64.h),

              // Eyebrow: VERIFICATION (Manrope 700 / 13 px / Line height 18 px)
              Text(
                'VERIFICATION',
                style: AppTypography.welcomeLabel(color: AppColors.textSecondary),
              ),

              // Spacing: 16 px
              SizedBox(height: 16.h),

              // Headline: Manrope 700 / 34–36 px / Line height 42–44 px
              Text(
                'Enter 4-digit code',
                style: AppTypography.mainHeadline(color: AppColors.textPrimary),
              ),

              // Spacing: 16 px
              SizedBox(height: 16.h),

              // Subtitle with Phone and Edit button: Manrope 500 / 16 px
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Sent to ',
                      style: AppTypography.bodyText(color: AppColors.textSecondary),
                    ),
                    Obx(() {
                      return Text(
                        controller.formattedPhone.value,
                        style: AppTypography.bodyText(color: AppColors.textPrimary).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      );
                    }),
                    SizedBox(width: 8.w),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Icon(
                        Iconsax.edit_2,
                        size: 16.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),

              // Spacing: 40 px
              SizedBox(height: 40.h),

              // 4-Digit Input Boxes (Height: 64 px / Radius: 16 px)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(4, (index) {
                  return _buildDigitBox(index);
                }),
              ),

              // Spacing: 24 px
              SizedBox(height: 24.h),

              // Resend Timer Row
              Center(
                child: Obx(() {
                  if (controller.canResend.value) {
                    return GestureDetector(
                      onTap: () => controller.resendOtp(),
                      child: Text(
                        'Resend code',
                        style: AppTypography.secondaryAction(color: AppColors.primary).copyWith(
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.primary,
                        ),
                      ),
                    );
                  }

                  final sec = controller.resendSeconds.value;
                  final formattedSec = sec < 10 ? '0$sec' : '$sec';
                  return Text(
                    'Resend code in 00:$formattedSec',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  );
                }),
              ),

              // Spacing: 32 px
              SizedBox(height: 32.h),

              // Primary CTA: Button height: 56 px / Corner radius: 20 px
              Obx(() {
                final isBusy = controller.isVerifying.value;

                return GestureDetector(
                  key: const ValueKey('verify_otp_button'),
                  onTap: isBusy ? null : () => controller.verifyOtp(),
                  child: Container(
                    width: double.infinity,
                    height: 56.h,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.24),
                          blurRadius: 18.r,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Center(
                      child: isBusy
                          ? SizedBox(
                              width: 24.w,
                              height: 24.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation(Colors.white),
                              ),
                            )
                          : Text(
                              'Verify & Continue',
                              style: AppTypography.buttonText(color: Colors.white),
                            ),
                    ),
                  ),
                );
              }),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDigitBox(int index) {
    return Container(
      width: 68.w,
      height: 64.h, // Input height: 64 px
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r), // Corner radius: inputs 16 px
        border: Border.all(
          color: const Color(0xFFE5E0D4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: TextField(
          key: ValueKey('otp_box_$index'),
          controller: controller.digitControllers[index],
          focusNode: controller.focusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 1,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          decoration: const InputDecoration(
            counterText: '',
            border: InputBorder.none,
          ),
          onChanged: (val) => controller.onDigitChanged(index, val),
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 48.w,
          height: 24.h,
          child: Image.asset(
            AppImages.logoMark,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Container(
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  'G',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          'GO JATRA',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF0B3019),
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}
