import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'appcolor.dart';

/// Centralized Application Configuration
/// Handles:
/// 1. Base URLs & API endpoints
/// 2. GetBox / Local Storage key names
/// 3. Standardized, premium snackbar presentations matching the Go Jatra design system
class AppConfig {
  AppConfig._();

  // ===========================================================================
  // 1. BASE URLS & API ENDPOINTS
  // ===========================================================================
  static const String appName = 'Go Jatra';
  static const String appVersion = '1.0.0';

  // Environment Base URLs
  static const String devBaseUrl = 'https://dev-api.gojatra.com/api/v1';
  static const String stagingBaseUrl = 'https://staging-api.gojatra.com/api/v1';
  static const String prodBaseUrl = 'https://api.gojatra.com/api/v1';

  // Active Base URL (toggle as needed for build flavors)
  static String baseUrl = prodBaseUrl;

  // Network Timeouts
  static const Duration connectTimeout = Duration(seconds: 25);
  static const Duration receiveTimeout = Duration(seconds: 25);

  // Authentication Endpoints
  static const String sendOtpEndpoint = '/auth/send-otp';
  static const String verifyOtpEndpoint = '/auth/verify-otp';
  static const String resendOtpEndpoint = '/auth/resend-otp';
  static const String refreshTokenEndpoint = '/auth/refresh-token';
  static const String logoutEndpoint = '/auth/logout';

  // User & Profile Endpoints
  static const String userProfileEndpoint = '/user/profile';
  static const String updateProfileEndpoint = '/user/update';

  // Rides & Booking Endpoints
  static const String rideEstimateEndpoint = '/rides/estimate';
  static const String createRideEndpoint = '/rides/create';
  static const String rideStatusEndpoint = '/rides/status';
  static const String cancelRideEndpoint = '/rides/cancel';
  static const String rideHistoryEndpoint = '/rides/history';

  // Places & Offers Endpoints
  static const String savedPlacesEndpoint = '/places/saved';
  static const String recentSearchesEndpoint = '/places/recent';
  static const String promoOffersEndpoint = '/offers';

  // ===========================================================================
  // 2. GETBOX / LOCAL STORAGE VARIABLE & KEY NAMES
  // ===========================================================================
  static const String boxName = 'gojatra_user_box';

  // Auth & Session Keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String isLoggedInKey = 'is_logged_in';
  static const String userIdKey = 'user_id';
  static const String userPhoneKey = 'user_phone';
  static const String userNameKey = 'user_name';
  static const String userEmailKey = 'user_email';

  // Onboarding & App State Keys
  static const String isFirstLaunchKey = 'is_first_launch';
  static const String hasCompletedOnboardingKey = 'has_completed_onboarding';

  // Cache & Location Keys
  static const String savedPickupKey = 'saved_pickup_location';
  static const String savedPlacesKey = 'saved_places_list';
  static const String recentSearchesKey = 'recent_searches_list';
  static const String activeRideKey = 'active_ride_data';

  // Preference Keys
  static const String appThemeKey = 'app_theme_mode';
  static const String appLocaleKey = 'app_locale';

  // ===========================================================================
  // 3. SNACKBAR PRESENTATION HELPERS
  // ===========================================================================
  /// Success Snackbar with forest green tint and checkmark icon
  static void showSuccess({
    required String title,
    required String message,
    Duration duration = const Duration(seconds: 3),
    SnackPosition position = SnackPosition.BOTTOM,
  }) {
    _showCustomSnackbar(
      title: title,
      message: message,
      icon: Iconsax.tick_circle,
      iconColor: AppColors.primary,
      accentColor: AppColors.primary,
      duration: duration,
      position: position,
    );
  }

  /// Error Snackbar with red-amber warning indicator
  static void showError({
    required String title,
    required String message,
    Duration duration = const Duration(seconds: 3),
    SnackPosition position = SnackPosition.BOTTOM,
  }) {
    _showCustomSnackbar(
      title: title,
      message: message,
      icon: Iconsax.danger,
      iconColor: const Color(0xFFD32F2F),
      accentColor: const Color(0xFFD32F2F),
      duration: duration,
      position: position,
    );
  }

  /// Warning Snackbar with warm gold indicator
  static void showWarning({
    required String title,
    required String message,
    Duration duration = const Duration(seconds: 3),
    SnackPosition position = SnackPosition.BOTTOM,
  }) {
    _showCustomSnackbar(
      title: title,
      message: message,
      icon: Iconsax.warning_2,
      iconColor: AppColors.accent,
      accentColor: AppColors.accent,
      duration: duration,
      position: position,
    );
  }

  /// Info Snackbar with brand green / dark indicator
  static void showInfo({
    required String title,
    required String message,
    Duration duration = const Duration(seconds: 3),
    SnackPosition position = SnackPosition.BOTTOM,
  }) {
    _showCustomSnackbar(
      title: title,
      message: message,
      icon: Iconsax.info_circle,
      iconColor: AppColors.textPrimary,
      accentColor: AppColors.textPrimary,
      duration: duration,
      position: position,
    );
  }

  // Internal standardized design system snackbar builder
  static void _showCustomSnackbar({
    required String title,
    required String message,
    required IconData icon,
    required Color iconColor,
    required Color accentColor,
    required Duration duration,
    required SnackPosition position,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: position,
      duration: duration,
      animationDuration: const Duration(milliseconds: 320),
      margin: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      borderRadius: 16.r,
      backgroundColor: Colors.white,
      colorText: AppColors.textPrimary,
      icon: Container(
        margin: EdgeInsets.only(left: 4.w, right: 6.w),
        padding: EdgeInsets.all(6.r),
        decoration: BoxDecoration(
          color: accentColor.withOpacity(0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: 20.sp,
        ),
      ),
      titleText: Text(
        title,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w700,
          fontSize: 15.sp,
          color: AppColors.textPrimary,
          height: 1.25,
        ),
      ),
      messageText: Text(
        message,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w500,
          fontSize: 13.sp,
          color: AppColors.textSecondary,
          height: 1.3,
        ),
      ),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 20.r,
          offset: const Offset(0, 6),
        ),
      ],
      borderWidth: 1.0,
      borderColor: const Color(0xFFEBE6DC),
      shouldIconPulse: false,
    );
  }
}
