import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../modules/onboarding/models/onboarding_model.dart';
import '../functions/app_config.dart';

class OnboardingService {
  OnboardingService._();
  static final OnboardingService instance = OnboardingService._();

  Future<void>? _inflightPreload;

  /// Returns cached onboarding screens synchronously (never null).
  /// Falls back to empty list if nothing has been cached yet.
  List<OnboardingModel> getCachedScreens() {
    try {
      final raw = getBox.read(ONBOARDING_CACHE_KEY);
      if (raw is List) {
        return raw
            .whereType<Map>()
            .map((e) => OnboardingModel.fromJson(Map<String, dynamic>.from(e)))
            .where((item) => item.headline.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  /// Fetches latest onboarding slides from API, saves to GetStorage, and
  /// precaches images in memory so OnboardingView opens with zero loading.
  Future<void> preloadAndCache() {
    _inflightPreload ??= _doPreload().whenComplete(() {
      _inflightPreload = null;
    });
    return _inflightPreload!;
  }

  Future<void> _doPreload() async {
    try {
      final res = await http
          .get(
            Uri.parse('$BASE_URL$USER_ONBOARDING_LIST_URL'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 6));

      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is List) {
        final rawList = (decoded['data'] as List)
            .whereType<Map<String, dynamic>>()
            .where((m) => (m['title'] ?? '').toString().trim().isNotEmpty)
            .toList();

        if (rawList.isNotEmpty) {
          await getBox.write(ONBOARDING_CACHE_KEY, rawList);

          final ctx = Get.context;
          if (ctx != null && ctx.mounted) {
            for (final item in rawList) {
              final model = OnboardingModel.fromJson(item);
              final url = model.imageUrl;
              if (url != null && url.isNotEmpty && ctx.mounted) {
                precacheImage(NetworkImage(url), ctx).catchError((_) {});
              }
            }
          }
        } else {
          await getBox.remove(ONBOARDING_CACHE_KEY);
        }
      }
    } catch (_) {
      // Keep existing GetStorage cache or default slides on network error.
    }
  }
}
