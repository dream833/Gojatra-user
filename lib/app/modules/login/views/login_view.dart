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
import 'widgets/welcome_road_illustration.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // Warm ivory #F8F6F0
      body: SafeArea(
        child: Obx(() {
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
      ),
    );
  }

  // ===========================================================================
  // SCREEN 1: WELCOME / SIGN-UP SCREEN (Artboard reference: 360 × 800 dp)
  // ===========================================================================
  Widget _buildWelcomeScreen(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    // On shorter phones, reduce the header-to-illustration gap from 56 dp to 40 dp, not font sizes
    final headerToIllustrationGap = screenHeight < 720 ? 40.h : 56.h;

    return SingleChildScrollView(
      key: const ValueKey('welcome_screen'),
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: 24.w,
      ), // Horizontal page padding: 24 dp
      child: Column(
        children: [
          // Top safe-area after status bar: 24 dp
          SizedBox(height: 24.h),

          // Header height: 40 dp (Logo mark 32×32 dp, gap 10 dp, wordmark 20 sp/700)
          SizedBox(
            height: 40.h,
            child: Center(child: _buildWelcomeBrandHeader()),
          ),

          // Top gap after header: 56 dp (or 40 dp on shorter phones)
          SizedBox(height: headerToIllustrationGap),

          // Illustration: 176 × 176 dp fixed box, centred horizontally
          const WelcomeRoadIllustration(),

          // Illustration → headline: 40 dp
          SizedBox(height: 40.h),

          // Headline: Manrope 700 / 36 sp / Line height 44 sp / Max width: 312 dp / Max 2 lines
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 312.w),
            child: Text(
              'Your city, on your\nterms.',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.mainHeadline(color: AppColors.textPrimary),
            ),
          ),

          // Headline → supporting copy: 16 dp
          SizedBox(height: 16.h),

          // Supporting copy: Manrope 500 / 17 sp / Line height 25 sp / Max width: 288 dp / Max 2 lines
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 288.w),
            child: Text(
              'Rides, deliveries, and dependable fares—one simple app.',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.supportingCopy(
                color: AppColors.textSecondary,
              ),
            ),
          ),

          // Supporting copy → primary button: 48 dp
          SizedBox(height: 48.h),

          // Primary CTA: Height 56 dp / Radius 18 dp / Fill #075B30 / Soft 10% shadow
          GestureDetector(
            onTap: () => controller.goToPhoneInput(),
            child: Container(
              width: double.infinity,
              height: 56.h,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(18.r), // Radius: 18 dp
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(
                      0.10,
                    ), // Soft green shadow at 10% opacity only
                    blurRadius: 12.r,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'Continue with phone',
                  style: AppTypography.primaryButton(color: Colors.white),
                ),
              ),
            ),
          ),

          // Primary button → secondary action: 24 dp
          SizedBox(height: 24.h),

          // Secondary action: Copy "I already have an account" / Text-only / Height 48 dp min target / #075B30
          GestureDetector(
            onTap: () => controller.goToPhoneInput(),
            child: Container(
              width: double.infinity,
              height: 48.h, // Minimum tap target: 48 dp high
              alignment: Alignment.center,
              child: Text(
                'I already have an account',
                style: AppTypography.secondaryAction(color: AppColors.primary),
              ),
            ),
          ),

          // Secondary action → legal copy: 32 dp
          SizedBox(height: 32.h),

          // Legal copy: Manrope 500 / 12 sp / Line height 18 sp / Links in green underlined
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: AppTypography.legalCopy(color: AppColors.textSecondary),
              children: [
                const TextSpan(text: 'By continuing, you agree to our '),
                TextSpan(
                  text: 'Terms of Service',
                  style: AppTypography.legalLinks(color: AppColors.primary),
                  recognizer: TapGestureRecognizer()..onTap = () {},
                ),
                const TextSpan(text: ' and '),
                TextSpan(
                  text: 'Privacy Policy',
                  style: AppTypography.legalLinks(color: AppColors.primary),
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
    );
  }

  // ===========================================================================
  // SCREEN 2: MOBILE-NUMBER SCREEN (Task page with open space restraint)
  // ===========================================================================
  Widget _buildMobileNumberScreen(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('phone_screen'),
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
                    onTap: () => controller.backToWelcome(),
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
                _buildWelcomeBrandHeader(),
              ],
            ),
          ),

          // Header to content area: 96 px (multiples of 8: 88–112 px)
          SizedBox(height: 96.h),

          // "WELCOME" label: Manrope 700 / 13 px / Line height 18 px
          Text(
            'WELCOME',
            style: AppTypography.welcomeLabel(color: AppColors.textSecondary),
          ),

          // "WELCOME" to headline: 16 px
          SizedBox(height: 14.h),

          // Main headline: Manrope 700 / 34–36 px / Line height 42–44 px
          Text(
            "What's your\nmobile number?",
            style: AppTypography.mainHeadline(color: AppColors.textPrimary),
          ),

          // Headline to helper text: 16 px
          SizedBox(height: 16.h),

          // Helper text: Manrope 500 / 16–17 px / Line height 24–25 px
          Text(
            "We'll send a one-time code to verify it.",
            style: AppTypography.supportingCopy(color: AppColors.textSecondary),
          ),

          // Helper text to phone field: 40 px
          SizedBox(height: 40.h),

          // Number field: ONE ROW: country selector, vertical divider, input
          // Input height: 64 px / Corner radius: 16 px
          Container(
            width: double.infinity,
            height: 64.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0xFFE5E0D4), width: 1.2),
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
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    children: [
                      Text(
                        controller.selectedCountry.value.flag,
                        style: TextStyle(fontSize: 18.sp),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        controller.selectedCountry.value.dialCode,
                        style: AppTypography.inputText(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20.sp,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),

                // Vertical Divider
                Container(
                  width: 1.w,
                  height: 32.h,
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
                    ),
                    decoration: InputDecoration(
                      hintText: '98765 43210',
                      hintStyle: AppTypography.inputText(
                        color: const Color(0xFFA1A9A4),
                      ),
                      counterText: '',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Phone field to CTA: 24 px
          SizedBox(height: 24.h),

          // Primary CTA: Button height: 56 px / Corner radius: 18–20 px
          GestureDetector(
            onTap: () => controller.sendOtpCode(),
            child: Container(
              width: double.infinity,
              height: 56.h,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(18.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.10),
                    blurRadius: 12.r,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'Send code',
                  style: AppTypography.primaryButton(color: Colors.white),
                ),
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
                  SizedBox(width: 12.w), // 12 px spacing as specified
                  Text(
                    'Your number stays private.',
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
          style: AppTypography.logoWordmark(color: AppColors.textPrimary),
        ),
      ],
    );
  }
}
