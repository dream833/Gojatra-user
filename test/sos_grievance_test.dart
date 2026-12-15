import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/services/app_translations.dart';
import 'package:gojtrauser/app/data/services/language_service.dart';
import 'package:gojtrauser/app/modules/home/controllers/home_controller.dart';
import 'package:gojtrauser/app/modules/home/views/widgets/home_profile_tab.dart';
import 'package:gojtrauser/app/widgets/sos_safety_sheet.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await AppTranslations.load();
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('SOS & Safety shows 112, 1800916897, 100% Safety and Profile has Grievance 7003318440', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 800),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en'),
          fallbackLocale: const Locale('en'),
          home: const Scaffold(body: SosSafetySheet()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SOS & 100% Safety'), findsOneWidget);
    expect(find.text('100% Safety Guaranteed'), findsOneWidget);
    expect(find.text('112'), findsOneWidget);
    expect(find.text('1800916897'), findsOneWidget);

    Get.put(LanguageService(), permanent: true);
    Get.put(HomeController());

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 800),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en'),
          fallbackLocale: const Locale('en'),
          home: const Scaffold(body: HomeProfileTab()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Grievance'), findsOneWidget);
    expect(find.text('Call Grievance Officer • 7003318440'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
  });
}
