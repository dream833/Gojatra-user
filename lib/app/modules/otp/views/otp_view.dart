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
    final screenHeight = MediaQuery.of(context).size.height;
    final topSpacer = screenHeight < 720 ? 220.h : 275.h;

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
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ),
                          _buildBrandHeader(),
                        ],
                      ),
                    ),

                    SizedBox(height: topSpacer),

                    // Soft frosted card over the white curve
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 26.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.90),
                        borderRadius: BorderRadius.circular(28.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.95),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 24.r,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // ── VERIFICATION ──
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  color: AppColors.warmBeige,
                                  thickness: 1,
                                  endIndent: 12.w,
                                ),
                              ),
                              Text(
                                'verification'.tr,
                                style: AppTypography.welcomeLabel(
                                  color: AppColors.primaryDark,
                                ).copyWith(letterSpacing: 1.8, fontSize: 12.sp),
                              ),
                              Expanded(
                                child: Divider(
                                  color: AppColors.warmBeige,
                                  thickness: 1,
                                  indent: 12.w,
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 14.h),

                          // Headline
                          Text(
                            'enter_4_digit'.tr,
                            textAlign: TextAlign.center,
                            style: AppTypography.mainHeadline(
                              color: AppColors.textPrimary,
                            ).copyWith(fontSize: 28.sp, fontWeight: FontWeight.w800),
                          ),

                          SizedBox(height: 10.h),

                          // Subtitle with Phone and Edit button
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'sent_to'.tr,
                                  style: AppTypography.bodyText(
                                    color: AppColors.textSecondary,
                                  ).copyWith(fontSize: 15.sp),
                                ),
                                Obx(() {
                                  return Text(
                                    controller.formattedPhone.value,
                                    style: AppTypography.bodyText(
                                      color: AppColors.textPrimary,
                                    ).copyWith(
                                      fontSize: 15.sp,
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

                          SizedBox(height: 24.h),

                          // 4-Digit Input Boxes (compact & evenly spaced)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(4, (index) {
                              return Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6.w),
                                child: _buildDigitBox(index),
                              );
                            }),
                          ),

                          SizedBox(height: 20.h),

                          // Resend Timer Row with clock icon
                          Center(
                            child: Obx(() {
                              if (controller.canResend.value) {
                                return GestureDetector(
                                  onTap: () => controller.resendOtp(),
                                  child: Text(
                                    'resend_code'.tr,
                                    style: AppTypography.secondaryAction(
                                      color: AppColors.primary,
                                    ).copyWith(
                                      decoration: TextDecoration.underline,
                                      decorationColor: AppColors.primary,
                                    ),
                                  ),
                                );
                              }

                              final sec = controller.resendSeconds.value;
                              final formattedSec = sec < 10 ? '0$sec' : '$sec';
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Iconsax.clock,
                                    size: 16.sp,
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    'resend_code_in'.trParams({'sec': formattedSec}),
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),

                          SizedBox(height: 22.h),

                          // Primary CTA: Pill shape with arrow
                          Obx(() {
                            final isBusy = controller.isVerifying.value;

                            return GestureDetector(
                              key: const ValueKey('verify_otp_button'),
                              onTap: isBusy ? null : () => controller.verifyOtp(),
                              child: Container(
                                width: double.infinity,
                                height: 54.h,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(28.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.24),
                                      blurRadius: 16.r,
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
                                            valueColor: AlwaysStoppedAnimation(
                                              Colors.white,
                                            ),
                                          ),
                                        )
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'verify_continue'.tr,
                                              style: AppTypography.buttonText(
                                                color: Colors.white,
                                              ).copyWith(fontSize: 16.5.sp),
                                            ),
                                            SizedBox(width: 10.w),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              color: Colors.white,
                                              size: 20.sp,
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                    SizedBox(height: 28.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDigitBox(int index) {
    return Container(
      width: 54.w,
      height: 54.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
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
