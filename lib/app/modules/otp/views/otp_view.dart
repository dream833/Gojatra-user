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
    final media = MediaQuery.of(context);
    final screenHeight = media.size.height;
    final isKeyboardOpen = media.viewInsets.bottom > 0;
    final topSpacer = isKeyboardOpen
        ? (screenHeight < 720 ? 95.h : 120.h)
        : (screenHeight < 720 ? 255.h : 315.h);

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
              child: Column(
                children: [
                  // Pinned Header: GO JATRA always stays visible
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                    child: SizedBox(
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
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            height: topSpacer,
                          ),

                    // Soft frosted card over the white curve
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 20.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(22.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.95),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 20.r,
                            offset: const Offset(0, 6),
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
                                  endIndent: 10.w,
                                ),
                              ),
                              Text(
                                'verification'.tr,
                                style: AppTypography.welcomeLabel(
                                  color: AppColors.primaryDark,
                                ).copyWith(letterSpacing: 1.6, fontSize: 10.5.sp),
                              ),
                              Expanded(
                                child: Divider(
                                  color: AppColors.warmBeige,
                                  thickness: 1,
                                  indent: 10.w,
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 10.h),

                          // Headline
                          Text(
                            'enter_4_digit'.tr,
                            textAlign: TextAlign.center,
                            style: AppTypography.mainHeadline(
                              color: AppColors.textPrimary,
                            ).copyWith(fontSize: 22.sp, fontWeight: FontWeight.w800),
                          ),

                          SizedBox(height: 6.h),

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
                                  ).copyWith(fontSize: 13.sp),
                                ),
                                Obx(() {
                                  return Text(
                                    controller.formattedPhone.value,
                                    style: AppTypography.bodyText(
                                      color: AppColors.textPrimary,
                                    ).copyWith(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  );
                                }),
                                SizedBox(width: 6.w),
                                GestureDetector(
                                  onTap: () => Get.back(),
                                  child: Icon(
                                    Iconsax.edit_2,
                                    size: 14.sp,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 18.h),

                          // 4-Digit Input Boxes (compact & evenly spaced)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(4, (index) {
                              return Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5.w),
                                child: _buildDigitBox(index),
                              );
                            }),
                          ),

                          SizedBox(height: 14.h),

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
                                      fontSize: 12.5.sp,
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
                                    size: 14.sp,
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(width: 5.w),
                                  Text(
                                    'resend_code_in'.trParams({'sec': formattedSec}),
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),

                          SizedBox(height: 16.h),

                          // Primary CTA: Pill shape with arrow
                          Obx(() {
                            final isBusy = controller.isVerifying.value;

                            return GestureDetector(
                              key: const ValueKey('verify_otp_button'),
                              onTap: isBusy ? null : () => controller.verifyOtp(),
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
                                  child: isBusy
                                      ? SizedBox(
                                          width: 20.w,
                                          height: 20.w,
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
                                              ).copyWith(fontSize: 15.sp),
                                            ),
                                            SizedBox(width: 8.w),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              color: Colors.white,
                                              size: 18.sp,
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
    ],
  ),
  ),
  );
}

  Widget _buildDigitBox(int index) {
    return Container(
      width: 46.w,
      height: 48.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xFFE5E0D4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6.r,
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
            fontSize: 19.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          decoration: const InputDecoration(
            counterText: '',
            isDense: true,
            contentPadding: EdgeInsets.zero,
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
