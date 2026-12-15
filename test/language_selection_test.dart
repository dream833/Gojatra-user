import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/services/app_translations.dart';
import 'package:gojtrauser/app/data/services/language_service.dart';
import 'package:gojtrauser/app/modules/home/controllers/home_controller.dart';
import 'package:gojtrauser/app/modules/home/views/widgets/home_profile_tab.dart';
import 'package:gojtrauser/app/modules/language_selection/controllers/language_selection_controller.dart';
import 'package:gojtrauser/app/modules/language_selection/views/language_selection_view.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await AppTranslations.load();
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Language selection loads en/bn/hi JSON and updates Profile tab', (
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
        builder: (context, child) => GetMaterialApp(
          translations: AppTranslations(),
          locale: const Locale('en'),
          fallbackLocale: const Locale('en'),
          home: const LanguageSelectionView(),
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

    // Select Bengali -> UI updates to bn.json
    await tester.ensureVisible(find.text('Bengali'));
    await tester.tap(find.text('Bengali'));
    await tester.runAsync(() => Future.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(langController.pendingCode.value, 'bn');
    expect(languageService.selectedLanguageName.value, 'Bengali');
    expect(Get.locale?.languageCode, 'bn');
    expect(find.text('আপনার পছন্দের\nভাষা বেছে নিন'), findsOneWidget);

    // Select Hindi -> UI updates to hi.json
    await tester.ensureVisible(find.text('Hindi'));
    await tester.tap(find.text('Hindi'));
    await tester.runAsync(() => Future.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(langController.pendingCode.value, 'hi');
    expect(Get.locale?.languageCode, 'hi');
    expect(find.text('अपनी पसंदीदा\nभाषा चुनें'), findsOneWidget);

    // Reset back to English default and verify Profile tab
    languageService.selectLanguage(LanguageService.supportedLanguages.first);
    await tester.pumpAndSettle();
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

    expect(find.text('Select language'), findsOneWidget);
    expect(find.text('English (Default)'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
  });
}
