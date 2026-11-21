import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'appcolor.dart';

class AppTypography {
  // Primary Font Family: Manrope (Unified throughout the entire app)
  static TextStyle get font => GoogleFonts.manrope();

  // Design System Typography Specifications
  // Logo wordmark: Manrope 700 / 20 sp / Line height 24 sp
  static TextStyle logoWordmark({Color color = AppColors.textPrimary}) =>
      GoogleFonts.manrope(
        fontSize: 20.sp,
        fontWeight: FontWeight.w700,
        color: color,
        height: 24 / 20,
        letterSpacing: 0.5,
      );

  // Main headline: 700 / 36 sp / Line height 44 sp
  static TextStyle mainHeadline({Color color = AppColors.textPrimary}) =>
      GoogleFonts.manrope(
        fontSize: 36.sp,
        fontWeight: FontWeight.w700,
        color: color,
        height: 44 / 36,
        letterSpacing: -0.5,
      );

  // Supporting copy: 500 / 17 sp / Line height 25 sp
  static TextStyle supportingCopy({Color color = AppColors.textSecondary}) =>
      GoogleFonts.manrope(
        fontSize: 17.sp,
        fontWeight: FontWeight.w500,
        color: color,
        height: 25 / 17,
      );

  // Welcome label: 700 / 13 px / Line height 18 px
  static TextStyle welcomeLabel({Color color = AppColors.textSecondary}) =>
      GoogleFonts.manrope(
        fontSize: 13.sp,
        fontWeight: FontWeight.w700,
        color: color,
        height: 18 / 13,
        letterSpacing: 1.2,
      );

  // Body text: 500 / 17 px / Line height 25 px
  static TextStyle bodyText({Color color = AppColors.textSecondary}) =>
      supportingCopy(color: color);

  // Input text: 500 / 18 px / Line height 24 px
  static TextStyle inputText({Color color = AppColors.textPrimary}) =>
      GoogleFonts.manrope(
        fontSize: 18.sp,
        fontWeight: FontWeight.w500,
        color: color,
        height: 24 / 18,
      );

  // Primary button: 700 / 18 sp / Line height 24 sp
  static TextStyle primaryButton({Color color = Colors.white}) =>
      GoogleFonts.manrope(
        fontSize: 18.sp,
        fontWeight: FontWeight.w700,
        color: color,
        height: 24 / 18,
      );

  // Backward-compatible alias
  static TextStyle buttonText({Color color = Colors.white}) =>
      primaryButton(color: color);

  // Secondary action: 600 / 16 px / Line height 24 px
  static TextStyle secondaryAction({Color color = AppColors.primary}) =>
      GoogleFonts.manrope(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: color,
        height: 24 / 16,
      );

  // Legal copy: 500 / 12 px / Line height 18 px
  static TextStyle legalCopy({Color color = AppColors.textSecondary}) =>
      GoogleFonts.manrope(
        fontSize: 12.sp,
        fontWeight: FontWeight.w500,
        color: color,
        height: 18 / 12,
      );

  // Legal links: 600 / 12 px / Line height 18 px
  static TextStyle legalLinks({Color color = AppColors.primary}) =>
      GoogleFonts.manrope(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        color: color,
        height: 18 / 12,
        decoration: TextDecoration.underline,
        decorationColor: color,
      );

  // Backward-compatible alias
  static TextStyle legalText({Color color = AppColors.textSecondary}) =>
      legalCopy(color: color);

  // 1. Main destination question (Weight 700, 32 px)
  static TextStyle destinationQuestion({Color color = Colors.white}) =>
      GoogleFonts.manrope(
        fontSize: 30.sp,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.5,
        height: 1.15,
      );

  // 2. Section titles (Weight 700, 28 px)
  static TextStyle sectionTitle({Color color = AppColors.textPrimary}) =>
      GoogleFonts.manrope(
        fontSize: 24.sp,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.4,
      );

  // 3. Ride name (Weight 700, 20 px)
  static TextStyle rideName({Color color = AppColors.textPrimary}) =>
      GoogleFonts.manrope(
        fontSize: 17.sp,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.2,
      );

  // Backward-compatible alias for rideType
  static TextStyle rideType({Color color = AppColors.textPrimary, double? fontSize}) =>
      GoogleFonts.manrope(
        fontSize: fontSize ?? 17.sp,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.2,
      );

  // 4. Fare (Weight 800, 28 px)
  static TextStyle fare({Color color = AppColors.textPrimary, double? fontSize}) =>
      GoogleFonts.manrope(
        fontSize: fontSize ?? 28.sp,
        fontWeight: FontWeight.w800,
        color: color,
        letterSpacing: -0.6,
      );

  // Backward-compatible alias for price
  static TextStyle price({Color color = AppColors.textPrimary, double? fontSize}) =>
      fare(color: color, fontSize: fontSize);

  static TextStyle priceDiscount({Color color = AppColors.textMuted, double? fontSize}) =>
      GoogleFonts.manrope(
        fontSize: fontSize ?? 12.sp,
        fontWeight: FontWeight.w500,
        color: color,
        decoration: TextDecoration.lineThrough,
      );

  // 5. Main button (Weight 700, 18 px)
  static TextStyle mainButton({Color color = Colors.white, double? fontSize}) =>
      GoogleFonts.manrope(
        fontSize: fontSize ?? 16.sp,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.2,
      );

  // Backward-compatible alias for primaryAction
  static TextStyle primaryAction({Color color = Colors.white, double? fontSize}) =>
      mainButton(color: color, fontSize: fontSize);

  // 6. Card details / ETA (Weight 500, 15–16 px)
  static TextStyle cardDetails({Color color = AppColors.textSecondary, double? fontSize}) =>
      GoogleFonts.manrope(
        fontSize: fontSize ?? 13.sp,
        fontWeight: FontWeight.w500,
        color: color,
        letterSpacing: -0.1,
      );

  // 7. Labels such as "Recommended" (Weight 700, 12–13 px)
  static TextStyle recommendedBadge({Color color = AppColors.primary, double? fontSize}) =>
      GoogleFonts.manrope(
        fontSize: fontSize ?? 11.sp,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: 0.2,
      );

  // Backward-compatible alias for badge
  static TextStyle badge({Color color = Colors.white, double? fontSize}) =>
      recommendedBadge(color: color, fontSize: fontSize);

  // Onboarding Typography Tokens
  // Headline: 32 px / 700
  static TextStyle onboardingHeadline({Color color = AppColors.textPrimary}) =>
      GoogleFonts.manrope(
        fontSize: 32.sp,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.6,
        height: 1.22,
      );

  // Body: 17 px / 500
  static TextStyle onboardingBody({Color color = AppColors.textSecondary}) =>
      GoogleFonts.manrope(
        fontSize: 17.sp,
        fontWeight: FontWeight.w500,
        color: color,
        letterSpacing: -0.2,
        height: 1.45,
      );

  // Eyebrow label: 13 px / 700
  static TextStyle onboardingEyebrow({Color color = AppColors.primary}) =>
      GoogleFonts.manrope(
        fontSize: 13.sp,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: 1.0,
      );

  // Brand Titles & Headings
  static TextStyle brandTitle({Color color = AppColors.textPrimary}) =>
      GoogleFonts.manrope(
        fontSize: 44.sp,
        fontWeight: FontWeight.w800, // ExtraBold (44–48 px)
        letterSpacing: 0.5,
        color: color,
      );

  // Splash Screen Typography
  // GO JATRA: ExtraBold, 44–48 px
  static TextStyle splashTitle({Color color = AppColors.textPrimary}) =>
      GoogleFonts.manrope(
        fontSize: 44.sp,
        fontWeight: FontWeight.w800, // ExtraBold
        letterSpacing: 0.5,
        color: color,
      );

  // Descriptor: Medium, 17–18 px
  static TextStyle splashDescriptor({Color color = AppColors.textPrimary}) =>
      GoogleFonts.manrope(
        fontSize: 17.sp,
        fontWeight: FontWeight.w500, // Medium
        color: color,
        letterSpacing: 0.2,
      );

  // Loading caption: Medium, 16 px
  static TextStyle splashLoadingCaption({Color color = AppColors.primary}) =>
      GoogleFonts.manrope(
        fontSize: 16.sp,
        fontWeight: FontWeight.w500, // Medium
        color: color,
        letterSpacing: 0.1,
      );

  static TextStyle headingLarge({Color color = AppColors.textPrimary}) =>
      GoogleFonts.manrope(
        fontSize: 22.sp,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.25,
      );

  // Location & Addresses
  static TextStyle locationTitle({Color color = AppColors.textPrimary}) =>
      GoogleFonts.manrope(
        fontSize: 14.sp,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle locationSubtitle({Color color = AppColors.textSecondary}) =>
      GoogleFonts.manrope(
        fontSize: 13.sp,
        fontWeight: FontWeight.w400,
        color: color,
      );
}
