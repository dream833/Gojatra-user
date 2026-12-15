import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class AppTranslations extends Translations {
  static final Map<String, Map<String, String>> _keys = {};

  static Future<void> load() async {
    for (final code in ['en', 'bn', 'hi']) {
      try {
        final raw = await rootBundle.loadString('assets/lang/$code.json');
        final decoded = json.decode(raw) as Map<String, dynamic>;
        _keys[code] = decoded.map((k, v) => MapEntry(k, v.toString()));
      } catch (_) {
        _keys.putIfAbsent(code, () => {});
      }
    }
  }

  @override
  Map<String, Map<String, String>> get keys => _keys;
}
