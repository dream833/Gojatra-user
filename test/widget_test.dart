import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/modules/bottom_nav/controllers/bottom_nav_controller.dart';
import 'package:gojtrauser/app/modules/home/controllers/home_controller.dart';
import 'package:gojtrauser/app/modules/home/views/widgets/home_shimmer_skeleton.dart';
import 'package:gojtrauser/app/modules/login/controllers/login_controller.dart';
import 'package:gojtrauser/app/modules/login/views/widgets/otp_loading_modal.dart';
import 'package:gojtrauser/app/modules/onboarding/controllers/onboarding_controller.dart';
import 'package:gojtrauser/app/modules/otp/controllers/otp_controller.dart';
import 'package:gojtrauser/main.dart';

void main() {
  testWidgets('Go Jatra Full Flow: Splash -> Onboarding -> Login -> OTP -> Home -> Booking', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const GoJatraApp());
    await tester.pump(const Duration(milliseconds: 200));

    // 1. Verify Splash Screen
    expect(find.text('GO '), findsWidgets);
    expect(find.text('JATRA'), findsWidgets);
    expect(find.text('Rides  •  Deliveries  •  Everyday'), findsOneWidget);
    expect(find.text('Moving your city, beautifully.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Fast-forward past splash (1.35s)
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();

    // 2. Verify 3-Step Flat Onboarding Flow
    final OnboardingController onbController = Get.find<OnboardingController>();
    expect(onbController.totalPages, 3);
    expect(onbController.currentIndex.value, 0);

    // Slide 1
    expect(find.text('Move through the city, effortlessly.'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    // Slide 1 -> Slide 2
    onbController.nextPage();
    await tester.pumpAndSettle();
    expect(onbController.currentIndex.value, 1);
    expect(find.text('Comfort, whenever you need it.'), findsOneWidget);

    // Slide 2 -> Slide 3
    onbController.nextPage();
    await tester.pumpAndSettle();
    expect(onbController.currentIndex.value, 2);
    expect(onbController.isLastPage, true);
    expect(find.text('Know your fare before you go.'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // 3. Tap Get Started -> Navigates to Login Screen
    onbController.getStarted();
    await tester.pumpAndSettle();

    // Verify Login Screen: Step 1 (Welcome)
    expect(find.text('Your city, on your\nterms.'), findsOneWidget);
    expect(find.text('Rides, deliveries, and dependable fares—one simple app.'), findsOneWidget);
    expect(find.text('Continue with phone'), findsOneWidget);
    expect(find.text('I already have an account'), findsOneWidget);

    final LoginController loginController = Get.find<LoginController>();
    expect(loginController.isPhoneInputStep.value, false);

    // 4. Tap "Continue with phone" -> Transitions to Step 2 (Phone Number Input)
    loginController.goToPhoneInput();
    await tester.pumpAndSettle();
    expect(loginController.isPhoneInputStep.value, true);
    expect(find.text('WELCOME'), findsOneWidget);
    expect(find.text("What's your\nmobile number?"), findsOneWidget);
    expect(find.text("We'll send a one-time code to verify it."), findsOneWidget);
    expect(find.text('Send code'), findsOneWidget);
    expect(find.text('Your number stays private.'), findsOneWidget);

    // Enter Mobile Number
    loginController.phoneController.text = '9876543210';
    await tester.pump();

    // 5. Tap "Send code" -> Triggers Loading Modal with 1.2s Rotating Ring
    loginController.sendOtpCode();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Verify Modal & Initial Text
    expect(loginController.isSendingCode.value, true);
    expect(find.byType(OtpLoadingModal), findsOneWidget);
    expect(find.text('Sending your code'), findsOneWidget);
    expect(find.text('This will only take a moment.'), findsOneWidget);

    // Fast-forward past 3 seconds -> Text updates to "Still working—thanks for waiting."
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Still working—thanks for waiting.'), findsOneWidget);

    // Settle network dispatch -> Navigates to OTP Verification View
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // 6. Verify OTP Verification View
    expect(find.text('VERIFICATION'), findsOneWidget);
    expect(find.text('Enter 4-digit code'), findsOneWidget);
    expect(find.text('Verify & Continue'), findsOneWidget);

    final OtpController otpController = Get.find<OtpController>();
    otpController.digitControllers[0].text = '1';
    otpController.digitControllers[1].text = '2';
    otpController.digitControllers[2].text = '3';
    otpController.digitControllers[3].text = '4';
    await tester.pump();

    // Verify OTP -> Transitions to Home
    otpController.verifyOtp();
    // Advance past the 650ms verification delay
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 50));

    // 7. Verify Home Skeleton Shimmer on entry
    final HomeController homeController = Get.find<HomeController>();
    expect(homeController.isLoading.value, true);
    expect(find.byType(HomeShimmerSkeleton), findsOneWidget);

    // Fast-forward past shimmer loader (1.1s)
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
    expect(homeController.isLoading.value, false);

    // 8. Verify Home Screen Content matching new design
    expect(find.text('GO JATRA'), findsWidgets);
    expect(find.text('Salt Lake, Kolkata'), findsWidgets);
    expect(find.text('Where are you going?'), findsOneWidget);
    expect(find.text('Search a destination'), findsOneWidget);
    expect(find.text('Choose a way to go'), findsOneWidget);
    expect(find.text('Go Bike'), findsOneWidget);
    expect(find.text('Go Mini'), findsOneWidget);
    expect(find.text('Go AC'), findsOneWidget);
    expect(find.text('Go Sedan'), findsOneWidget);

    // Select Go Sedan to verify category selection and Recommended badge
    homeController.selectCategory(3);
    await tester.pumpAndSettle();
    expect(find.text('Recommended'), findsOneWidget);

    // Release state: verify state release sets selectedCategoryIndex to -1
    homeController.clearSelectedCategory();
    await tester.pumpAndSettle();
    expect(homeController.selectedCategoryIndex.value, -1);

    expect(find.text('Reliable rides, clear fares.'), findsOneWidget);
    expect(find.text('Verified captains · Upfront pricing'), findsOneWidget);
    expect(find.text('Offers for you'), findsOneWidget);
    expect(find.text('₹75 off your first ride'), findsOneWidget);
    expect(find.text('Save 20% on cab rides'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Offers'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // 9. Verify Bottom Navigation Tab Switching via BottomNavController
    final BottomNavController bottomNavController = Get.find<BottomNavController>();
    // Switch to Activity Tab
    bottomNavController.changeTab(1);
    await tester.pumpAndSettle();
    expect(find.text('Your Activity'), findsOneWidget);

    // Switch to Offers Tab
    bottomNavController.changeTab(2);
    await tester.pumpAndSettle();
    expect(find.text('Savings picked for your next ride'), findsOneWidget);

    // Switch to Profile Tab
    bottomNavController.changeTab(3);
    await tester.pumpAndSettle();
    expect(find.text('Profile & account'), findsOneWidget);
    expect(find.text('SBS'), findsOneWidget);

    // Return to Home Tab
    bottomNavController.goToHome();
    await tester.pumpAndSettle();
    expect(find.text('Where are you going?'), findsOneWidget);

    // 10. Tap destination search -> Navigates to Booking Flow
    homeController.openBooking();
    await tester.pumpAndSettle();

    // Verify Ride Booking Screen
    expect(find.text('Available Options'), findsOneWidget);
    expect(find.text('SOS & Safety'), findsOneWidget);

    // 11. Navigate back to Home -> State is released, no car selected
    Get.back();
    await tester.pumpAndSettle();
    expect(homeController.selectedCategoryIndex.value, -1);
  });
}
