import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:gojtrauser/app/data/config/app_config.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/services/app_translations.dart';
import 'package:gojtrauser/app/data/services/connectivity_service.dart';
import 'package:gojtrauser/app/data/services/language_service.dart';
import 'package:gojtrauser/app/data/services/location_service.dart';

import 'app/routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await AppTranslations.load();

  // Register permanent services
  Get.put(ConnectivityService(), permanent: true);
  Get.put(LocationService(), permanent: true);
  Get.put(LanguageService(), permanent: true);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const GoJatraApp());
}

class GoJatraApp extends GetView {
  const GoJatraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 800),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        final textTheme = GoogleFonts.manropeTextTheme(
          Theme.of(context).textTheme,
        );

        final languageService = Get.find<LanguageService>();

        return GetMaterialApp(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          translations: AppTranslations(),
          locale: Locale(languageService.selectedLanguageCode.value),
          fallbackLocale: const Locale('en'),
          theme: ThemeData(
            useMaterial3: true,
            fontFamily: GoogleFonts.manrope().fontFamily,
            textTheme: textTheme,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              primary: AppColors.primary,
              secondary: AppColors.accent,
              surface: AppColors.surface,
            ),
            scaffoldBackgroundColor: AppColors.background,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: IconThemeData(color: AppColors.textPrimary),
              systemOverlayStyle: SystemUiOverlayStyle.dark,
            ),
          ),
          initialRoute: AppPages.INITIAL,
          getPages: AppPages.routes,
        );
      },
    );
  }
}
