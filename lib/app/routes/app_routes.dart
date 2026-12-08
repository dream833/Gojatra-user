part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const SPLASH = _Paths.SPLASH;
  static const ONBOARDING = _Paths.ONBOARDING;
  static const LOGIN = _Paths.LOGIN;
  static const OTP = _Paths.OTP;
  static const REGISTER = _Paths.REGISTER;
  static const HOME = _Paths.HOME;
  static const BOOKING = _Paths.BOOKING;
  static const SAVED_PLACES = _Paths.SAVED_PLACES;
  static const PAYMENT_METHODS = _Paths.PAYMENT_METHODS;
  static const WALLET = _Paths.WALLET;
  static const EDIT_PROFILE = _Paths.EDIT_PROFILE;
  static const NOTIFICATIONS = _Paths.NOTIFICATIONS;
  static const PICKUP_LOCATION = _Paths.PICKUP_LOCATION;
  static const TRIP_DETAILS = _Paths.TRIP_DETAILS;
  static const ADD_NEW_PLACE = _Paths.ADD_NEW_PLACE;
  static const PLAN_RIDE = _Paths.PLAN_RIDE;
  static const LANGUAGE_SELECTION = _Paths.LANGUAGE_SELECTION;
}

abstract class _Paths {
  _Paths._();
  static const SPLASH = '/splash';
  static const ONBOARDING = '/onboarding';
  static const LOGIN = '/login';
  static const OTP = '/otp';
  static const REGISTER = '/register';
  static const HOME = '/home';
  static const BOOKING = '/booking';
  static const SAVED_PLACES = '/saved-places';
  static const PAYMENT_METHODS = '/payment-methods';
  static const WALLET = '/wallet';
  static const EDIT_PROFILE = '/edit-profile';
  static const NOTIFICATIONS = '/notifications';
  static const PICKUP_LOCATION = '/pickup-location';
  static const TRIP_DETAILS = '/trip-details';
  static const ADD_NEW_PLACE = '/add-new-place';
  static const PLAN_RIDE = '/plan-ride';
  static const LANGUAGE_SELECTION = '/language-selection';
}
