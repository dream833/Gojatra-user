import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import 'package:gojtrauser/app/data/config/app_typography.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/config/appimages.dart';

import '../controllers/login_controller.dart';
import 'widgets/otp_loading_modal.dart';
import 'widgets/terms_underline_painter.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // Warm ivory #F8F6F0
      body: Obx(() {
        return Stack(
          children: [
            // Main content switches between Step 1 (Welcome) and Step 2 (Mobile Number)
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              transitionBuilder: (child, animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: controller.isPhoneInputStep.value
                  ? _buildMobileNumberScreen(context)
                  : _buildWelcomeScreen(context),
            ),

            // Step 3: Loading Modal Overlay (55–60% opacity backdrop + 24px radius modal)
            if (controller.isSendingCode.value) const OtpLoadingModal(),
          ],
        );
      }),
    );
  }

  Widget _buildWelcomeScreen(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final illustrationSpacer = screenHeight < 720 ? 280.h : 350.h;

    return SizedBox.expand(
      key: const ValueKey('welcome_screen'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(AppImages.loginWelcomeBg, fit: BoxFit.cover),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: 24.w,
              ), // Horizontal page padding: 24 dp
              child: Column(
                children: [
                  // Top safe-area after status bar: 16 dp
                  SizedBox(height: 16.h),

                  // Header height: 40 dp (Logo mark 32×32 dp, gap 10 dp, wordmark 20 sp/700)
                  SizedBox(
                    height: 40.h,
                    child: Center(child: _buildWelcomeBrandHeader()),
                  ),

                  // Leave upper illustration (Victoria Memorial, taxi, pin) unobstructed
                  SizedBox(height: illustrationSpacer),

                  // Headline: "Your city," / "on your terms." with green accent & golden curve
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 312.w),
                    child: Column(
                      children: [
                        Text(
                          'your_city'.tr,
                          textAlign: TextAlign.center,
                          style: AppTypography.mainHeadline(
                            color: AppColors.textPrimary,
                          ).copyWith(fontWeight: FontWeight.w800),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'on_your'.tr,
                              style: AppTypography.mainHeadline(
                                color: AppColors.textPrimary,
                              ).copyWith(fontWeight: FontWeight.w800),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'terms'.tr,
                                  style: AppTypography.mainHeadline(
                                    color: AppColors.freshGreen,
                                  ).copyWith(fontWeight: FontWeight.w800),
                                ),
                                CustomPaint(
                                  size: Size(96.w, 8.h),
                                  painter: TermsUnderlinePainter(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Headline → supporting copy: 12 dp
                  SizedBox(height: 12.h),

                  // Supporting copy: Manrope 500 / 17 sp / Line height 25 sp / Max width: 288 dp / Max 2 lines
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 288.w),
                    child: Text(
                      'login_subtitle'.tr,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.supportingCopy(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),

                  // Supporting copy → primary button: 28 dp
                  SizedBox(height: 28.h),

                  // Primary CTA: Pill shape, #075B30, soft green glow, arrow icon
                  GestureDetector(
                    onTap: () => controller.goToPhoneInput(),
                    child: Container(
                      width: double.infinity,
                      height: 54.h,
                      margin: EdgeInsets.symmetric(horizontal: 12.w),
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
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'continue_with_phone'.tr,
                            style: AppTypography.primaryButton(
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

                  // Primary button → legal copy: 28 dp
                  SizedBox(height: 28.h),

                  // Legal copy: Manrope 500 / 12 sp / Line height 18 sp / Links in green underlined
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: AppTypography.legalCopy(
                        color: AppColors.textSecondary,
                      ),
                      children: [
                        TextSpan(text: 'terms_prefix'.tr),
                        TextSpan(
                          text: 'terms_of_service'.tr,
                          style: AppTypography.legalLinks(
                            color: AppColors.primary,
                          ),
                          recognizer: TapGestureRecognizer()..onTap = () {},
                        ),
                        TextSpan(text: 'and'.tr),
                        TextSpan(
                          text: 'privacy_policy'.tr,
                          style: AppTypography.legalLinks(
                            color: AppColors.primary,
                          ),
                          recognizer: TapGestureRecognizer()..onTap = () {},
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                  ),

                  // Legal copy: Place it at least 24 dp above the bottom gesture-safe area
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // SCREEN 2: MOBILE-NUMBER SCREEN
  // ===========================================================================
  Widget _buildMobileNumberScreen(BuildContext context) {
    final media = MediaQuery.of(context);
    final screenHeight = media.size.height;
    final isKeyboardOpen = media.viewInsets.bottom > 0;
    final topSpacer = isKeyboardOpen
        ? (screenHeight < 720 ? 110.h : 191.h)
        : (screenHeight < 720 ? 255.h : 310.h);

    return SizedBox.expand(
      key: const ValueKey('phone_screen'),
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
                  padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 0),
                  child: SizedBox(
                    height: 48.h,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () => controller.backToWelcome(),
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
                        _buildWelcomeBrandHeader(),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: topSpacer,
                        ),
                        Text(
                          'welcome'.tr,
                          style: AppTypography.welcomeLabel(
                            color: AppColors.textSecondary,
                          ).copyWith(fontSize: 11.5.sp),
                        ),
                        SizedBox(height: 5.h),
                        Container(
                          width: 28.w,
                          height: 2.5.h,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          'mobile_number_title'.tr,
                          style:
                              AppTypography.mainHeadline(
                                color: AppColors.textPrimary,
                              ).copyWith(
                                fontSize: 26.sp,
                                height: 1.2,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'mobile_number_subtitle'.tr,
                          style: AppTypography.supportingCopy(
                            color: AppColors.textSecondary,
                          ).copyWith(fontSize: 13.5.sp, height: 1.4),
                        ),
                        SizedBox(height: 20.h),

                        // Number field: ONE ROW: country selector, vertical divider, input
                        // Input height: 52 px / Corner radius: 14 px
                        Container(
                          width: double.infinity,
                          height: 52.h,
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
                          child: Row(
                            children: [
                              // Country Selector (+91)
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12.w),
                                child: Row(
                                  children: [
                                    Text(
                                      controller.selectedCountry.value.flag,
                                      style: TextStyle(fontSize: 16.sp),
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      controller.selectedCountry.value.dialCode,
                                      style: AppTypography.inputText(
                                        color: AppColors.textPrimary,
                                      ).copyWith(fontSize: 15.sp),
                                    ),
                                    SizedBox(width: 2.w),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 18.sp,
                                      color: AppColors.textSecondary,
                                    ),
                                  ],
                                ),
                              ),

                              // Vertical Divider
                              Container(
                                width: 1.w,
                                height: 26.h,
                                color: const Color(0xFFE5E0D4),
                              ),

                              // Mobile Number Input: Strictly capped at 10 digits
                              Expanded(
                                child: TextField(
                                  controller: controller.phoneController,
                                  focusNode: controller.phoneFocusNode,
                                  keyboardType: TextInputType.phone,
                                  maxLength: 10,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(10),
                                  ],
                                  style: AppTypography.inputText(
                                    color: AppColors.textPrimary,
                                  ).copyWith(fontSize: 15.sp),
                                  decoration: InputDecoration(
                                    hintText: '98765 43210',
                                    hintStyle: AppTypography.inputText(
                                      color: const Color(0xFFA1A9A4),
                                    ).copyWith(fontSize: 15.sp),
                                    counterText: '',
                                    isDense: true,
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Phone field to CTA: 18 px
                        SizedBox(height: 18.h),

                        // Primary CTA: Pill shape, #075B30, soft green glow, arrow icon
                        GestureDetector(
                          onTap: () => controller.sendOtpCode(),
                          child: Container(
                            width: double.infinity,
                            height: 48.h,
                            margin: EdgeInsets.symmetric(horizontal: 12.w),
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
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'send_code'.tr,
                                  style: AppTypography.primaryButton(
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

                        // CTA to privacy note: 32 px
                        SizedBox(height: 32.h),

                        // Shield icon to privacy text: 12 px
                        Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Iconsax.shield_tick,
                                  size: 20.sp,
                                  color: AppColors.primary,
                                ),
                                SizedBox(
                                  width: 12.w,
                                ), // 12 px spacing as specified
                                Text(
                                  'number_private'.tr,
                                  style: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: 32.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Header Brand Row (Logo mark 32×32 dp, Gap 10 dp, Wordmark 20 sp / 700 / 24 sp)
  Widget _buildWelcomeBrandHeader() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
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
        SizedBox(width: 10.w), // Gap from logo mark to wordmark: 10 dp
        Text(
          'GO JATRA',
          style: AppTypography.logoWordmark(color: AppColors.primaryDark),
        ),
      ],
    );
  }
}
