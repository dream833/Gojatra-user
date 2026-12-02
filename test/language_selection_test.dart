import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/services/language_service.dart';
import 'package:gojtrauser/app/modules/home/controllers/home_controller.dart';
import 'package:gojtrauser/app/modules/home/views/widgets/home_profile_tab.dart';
import 'package:gojtrauser/app/modules/language_selection/controllers/language_selection_controller.dart';
import 'package:gojtrauser/app/modules/language_selection/views/language_selection_view.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Language selection defaults to English and updates Profile tab', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final languageService = Get.put(LanguageService(), permanent: true);
    final langController = Get.put(LanguageSelectionController());

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 800),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => const GetMaterialApp(
          home: LanguageSelectionView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(languageService.selectedLanguageCode.value, 'en');
    expect(languageService.selectedLanguageName.value, 'English');
    expect(find.text('Choose your\npreferred language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    // Select Bengali
    await tester.tap(find.text('Bengali'));
    await tester.pumpAndSettle();
    expect(langController.pendingCode.value, 'bn');
    expect(languageService.selectedLanguageName.value, 'Bengali');

    // Reset back to English default and verify Profile tab
    languageService.selectLanguage(LanguageService.supportedLanguages.first);
    Get.put(HomeController());

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 800),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => const GetMaterialApp(
          home: Scaffold(body: HomeProfileTab()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Select language'), findsOneWidget);
    expect(find.text('English (Default)'), findsOneWidget);
  });
}
