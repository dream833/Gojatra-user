import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LanguageOption {
  final String code;
  final String name;
  final String nativeName;
  final String regionHint;

  const LanguageOption({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.regionHint,
  });
}

class LanguageService extends GetxService {
  static const List<LanguageOption> supportedLanguages = [
    LanguageOption(
      code: 'en',
      name: 'English',
      nativeName: 'English',
      regionHint: 'Default',
    ),
    LanguageOption(
      code: 'bn',
      name: 'Bengali',
      nativeName: 'বাংলা',
      regionHint: 'West Bengal',
    ),
    LanguageOption(
      code: 'hi',
      name: 'Hindi',
      nativeName: 'हिन्दी',
      regionHint: 'India',
    ),
  ];

  // Default language is English for now
  final selectedLanguageCode = 'en'.obs;
  final selectedLanguageName = 'English'.obs;
  final selectedNativeName = 'English'.obs;

  LanguageOption get currentLanguage {
    return supportedLanguages.firstWhere(
      (lang) => lang.code == selectedLanguageCode.value,
      orElse: () => supportedLanguages.first,
    );
  }

  void selectLanguage(LanguageOption option) {
    selectedLanguageCode.value = option.code;
    selectedLanguageName.value = option.name;
    selectedNativeName.value = option.nativeName;
    Get.updateLocale(Locale(option.code));
  }
}
