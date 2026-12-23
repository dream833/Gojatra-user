// ignore_for_file: constant_identifier_names

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'secrets.dart';

const String BASE_URL = 'https://api.gojatra.in';
const String GOOGLE_MAPS_API_KEY = googleMapsApiKey;
const String USER_TOKEN = 'auth_token';
const String USER_DATA = 'user_data';
const String ONBOARDING_CACHE_KEY = 'cached_onboarding_screens';

// User App Auth & Onboarding Endpoints
const String USER_ONBOARDING_LIST_URL = '/app/api/user/onboarding/list';
const String CHECK_USER_URL = '/app/api/user/auth/check_user';
const String RESEND_OTP_URL = '/app/api/user/auth/resend_otp';
const String VERIFY_OTP_URL = '/app/api/user/auth/verify_otp';
const String REGISTER_URL = '/app/api/user/auth/register';
const String USER_PROFILE_URL = '/app/api/user/auth/profile';
const String LOGOUT_URL = '/app/api/user/auth/logout';
const String USER_OFFERS_LIST_URL = '/app/api/user/offers/list';
const String USER_OFFERS_APPLY_URL = '/app/api/user/offers/apply';
const String USER_ADS_LIST_URL = '/app/api/user/ads/list';
const String USER_ADS_TRACK_URL = '/app/api/user/ads/track';
const String USER_TERMS_URL = '/app/api/user/terms/get_terms';
const String MAPS_ZONES_URL = '/app/api/user/maps/zones';
const String MAPS_CHECK_ZONE_URL = '/app/api/user/maps/check_zone';
const String MAPS_AUTOCOMPLETE_URL = '/app/api/user/maps/places_autocomplete';
const String MAPS_PLACE_DETAILS_URL = '/app/api/user/maps/place_details';
const String MAPS_GEOCODE_URL = '/app/api/user/maps/geocode';
const String MAPS_DIRECTIONS_URL = '/app/api/user/maps/directions';
const String RIDES_ESTIMATE_URL = '/app/api/user/rides/estimate';
const String RIDES_CREATE_URL = '/app/api/user/rides/create';
const String RIDES_LIST_URL = '/app/api/user/rides/list';
const String RIDES_STATUS_URL = '/app/api/user/rides/status';
const String RIDES_CANCEL_URL = '/app/api/user/rides/cancel';
const String RIDES_CLEAR_DUE_URL = '/app/api/user/rides/clear_due';

final GetStorage getBox = GetStorage();
final RxBool isDebugMode = kDebugMode.obs;
