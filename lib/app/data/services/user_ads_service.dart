import 'dart:convert';
import 'package:http/http.dart' as http;
import '../functions/app_config.dart';

class AdBannerItem {
  final int id;
  final String title;
  final String? sponsorName;
  final String imageUrl;
  final String? targetUrl;
  final String placement;

  const AdBannerItem({
    required this.id,
    required this.title,
    this.sponsorName,
    required this.imageUrl,
    this.targetUrl,
    this.placement = 'home_banner',
  });

  factory AdBannerItem.fromJson(Map<String, dynamic> json) {
    return AdBannerItem(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      title: (json['title'] ?? '').toString(),
      sponsorName: json['sponsor_name']?.toString(),
      imageUrl: (json['image_url'] ?? json['image'] ?? '').toString(),
      targetUrl: json['target_url']?.toString(),
      placement: (json['placement'] ?? 'home_banner').toString(),
    );
  }
}

class UserAdsService {
  UserAdsService._();
  static final UserAdsService instance = UserAdsService._();

  final Set<int> _trackedImpressions = <int>{};

  Future<List<AdBannerItem>> fetchAds({
    String placement = 'home_banner',
    String? city,
  }) async {
    try {
      final params = <String, String>{'placement': placement};
      if (city != null && city.trim().isNotEmpty) {
        params['city'] = city.trim();
      }
      final uri = Uri.parse(
        '$BASE_URL$USER_ADS_LIST_URL',
      ).replace(queryParameters: params);
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (!res.body.trimLeft().startsWith('{')) return [];
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> && decoded['success'] == true) {
        final raw = decoded['data']?['ads'];
        if (raw is List) {
          return raw
              .whereType<Map<String, dynamic>>()
              .map(AdBannerItem.fromJson)
              .where((a) => a.id > 0 && a.imageUrl.isNotEmpty)
              .toList();
        }
      }
    } catch (_) {}
    return [];
  }

  Future<void> trackImpressionOnce(int adId) async {
    if (adId <= 0 || _trackedImpressions.contains(adId)) return;
    _trackedImpressions.add(adId);
    await _trackEvent(adId, 'impression');
  }

  Future<void> trackClick(int adId) async {
    if (adId <= 0) return;
    await _trackEvent(adId, 'click');
  }

  Future<void> _trackEvent(int adId, String event) async {
    try {
      final uri = Uri.parse('$BASE_URL$USER_ADS_TRACK_URL');
      await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'ad_id': adId, 'event': event}),
          )
          .timeout(const Duration(seconds: 8));
    } catch (_) {}
  }
}
