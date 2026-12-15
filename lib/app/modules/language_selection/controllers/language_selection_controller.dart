import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/app_config.dart';
import 'package:gojtrauser/app/data/services/language_service.dart';
import '../../../routes/app_pages.dart';

class LanguageSelectionController extends GetxController {
  late final LanguageService _languageService;
  final isFromProfile = false.obs;
  final pendingCode = 'en'.obs;

  List<LanguageOption> get languages => LanguageService.supportedLanguages;

  @override
  void onInit() {
    super.onInit();
    _languageService = Get.isRegistered<LanguageService>()
        ? Get.find<LanguageService>()
        : Get.put(LanguageService(), permanent: true);

    pendingCode.value = _languageService.selectedLanguageCode.value;

    final args = Get.arguments;
    if (args is Map && args['fromProfile'] == true) {
      isFromProfile.value = true;
    }
  }

  void pickLanguage(LanguageOption option) {
    HapticFeedback.selectionClick();
    _languageService.selectLanguage(option);
    pendingCode.value = option.code;
    update();
  }

  void confirmSelection() {
    HapticFeedback.mediumImpact();
    final chosen = languages.firstWhere(
      (l) => l.code == pendingCode.value,
      orElse: () => languages.first,
    );
    _languageService.selectLanguage(chosen);

    if (isFromProfile.value) {
      Get.back();
      AppConfig.showSuccess(
        title: 'language_updated_title'.tr,
        message: 'language_updated_msg'.trParams({'lang': chosen.nativeName}),
      );
    } else {
      Get.offNamed(Routes.ONBOARDING);
    }
  }
}
