// ignore_for_file: non_constant_identifier_names, constant_identifier_names

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

final getBox = GetStorage();
var BASE_URL = "https://api.gojatra.in/app/api/";
const String USER_ID = "user_id";
const String IS_USER_LOGGED_IN = "IS_USER_LOGGED_IN";
const String USER_TOKEN = "TOKEN";
const String USER_ROLE_ID = "ROLE_ID";
const String USER_NAME = "user_name";
const String USER_EMAIL = "user_email";
const String USER_PASSWORD = "password";
const String VEHICLE_ID = "vehicle_id";
const String USER_PHONE = "user_phone";
const String USER_LOGIN = "login_true";
const String HIDEBUYNOW = "buy_now";
const String USER_OTP = "MY OTP";
const String REFERRAL_CODE = "referral_code";
const String FORGOTFIELD = "forgot-feild-data";
const String TEACHER_NAME = "teacher_name";
const String CUSTOMER_ORDER = "customer_order";
const String USER_IMAGE_URL = "user_image_url";
const String USER_PUNCH_IN_TIME = "user_punch_in_time";
const String USER_PUNCH_IN_SELFIE_PATH = "user_punch_in_selfie_path";
const String USER_SELECTED_AREA_ID = "user_selected_area_id";
const String USER_SELECTED_ROUTE_ID = "user_selected_route_id";
const String USER_ROUTE_NAME = "user_route_name";
const String USER_ROUTE_DESCRIPTION = "user_route_description";
const String USER_INVOICE_IDS = "user_invoice_ids";
const String USER_INVOICE_PDF_URLS = "user_invoice_pdf_urls";
const String USER_IS_ON_BREAK = "user_is_on_break";
const String ADMIN_CONTACT_PHONE = "admin_contact_phone";
const String ADMIN_CONTACT_EMAIL = "admin_contact_email";
const String SAVED_LOGIN_MOBILE = "saved_login_mobile";
const String SAVED_LOGIN_PASSWORD = "saved_login_password";

var isDebugMode = true.obs;

void SHOW_SNACKBAR({int? duration, String? message, bool? isSuccess}) {
  final snackbar = GetSnackBar(
    icon: Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w),
      // child: Image(
      //   height: 50.h,
      //   width: 100.w,
      //   fit: BoxFit.contain,
      //   image: AssetImage(AppImage.logo),
      // ),
    ),
    backgroundColor: (isSuccess ?? true) ? Colors.teal : Colors.red,
    duration: Duration(milliseconds: duration ?? 2500),
    message: message ?? "No Message",
  );
  Get.showSnackbar(snackbar);
}

void showSnack(String title, String msg, {Color bg = Colors.black}) {
  Get.showSnackbar(
    GetSnackBar(
      title: title,
      message: msg,
      duration: const Duration(seconds: 2),
      backgroundColor: bg,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      borderRadius: 8,
    ),
  );
}

// final snackbar
void showTopSnack(String msg, {bool isError = false}) {
  final context = Get.key.currentContext!;

  // Colors based on success or error
  final Color bgColor = isError ? Colors.red.shade50 : Colors.blue.shade50;
  final Color textColor = isError ? Colors.red : Colors.teal;
  final IconData icon = isError ? Icons.error : Icons.check_circle;

  ScaffoldMessenger.of(context).clearMaterialBanners();

  ScaffoldMessenger.of(context).showMaterialBanner(
    MaterialBanner(
      backgroundColor: bgColor,
      content: Text(
        msg,
        style: TextStyle(
          color: textColor,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      leading: Icon(icon, color: textColor),
      actions: const [SizedBox.shrink()],
    ),
  );

  Future.delayed(const Duration(seconds: 3), () {
    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(context).clearMaterialBanners();
  });
}

class AppConfig {
  static const String appName = 'Go Jatra';

  static void showSuccess({required String title, required String message}) {
    showSnack(title, message, bg: Colors.teal);
  }

  static void showError({required String title, required String message}) {
    showSnack(title, message, bg: Colors.red);
  }

  static void showInfo({required String title, required String message}) {
    showSnack(title, message, bg: Colors.blueGrey);
  }
}
