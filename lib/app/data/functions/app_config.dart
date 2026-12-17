// ignore_for_file: constant_identifier_names

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

const String BASE_URL = 'https://api.gojatra.in';
const String GOOGLE_MAPS_API_KEY = 'YOUR_GOOGLE_MAPS_API_KEY';
const String USER_TOKEN = 'auth_token';
const String USER_DATA = 'user_data';

// User App Auth Endpoints
const String CHECK_USER_URL = '/app/api/user/auth/check_user';
const String RESEND_OTP_URL = '/app/api/user/auth/resend_otp';
const String VERIFY_OTP_URL = '/app/api/user/auth/verify_otp';
const String REGISTER_URL = '/app/api/user/auth/register';
const String USER_PROFILE_URL = '/app/api/user/auth/profile';
const String LOGOUT_URL = '/app/api/user/auth/logout';
const String USER_OFFERS_LIST_URL = '/app/api/user/offers/list';
const String USER_OFFERS_APPLY_URL = '/app/api/user/offers/apply';

final GetStorage getBox = GetStorage();
final RxBool isDebugMode = kDebugMode.obs;
