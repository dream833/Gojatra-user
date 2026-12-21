import '../../../data/functions/app_config.dart';

class OnboardingModel {
  final String eyebrow;
  final String headline;
  final String body;
  final String illustrationId;
  final String? imageUrl;
  final String tag;

  const OnboardingModel({
    required this.eyebrow,
    required this.headline,
    required this.body,
    this.illustrationId = 'bike',
    this.imageUrl,
    this.tag = '',
  });

  factory OnboardingModel.fromJson(Map<String, dynamic> json) {
    final rawImg = (json['image_url'] ?? json['image'] ?? '').toString().trim();
    String? resolvedUrl;
    if (rawImg.isNotEmpty) {
      if (rawImg.startsWith('http://') || rawImg.startsWith('https://')) {
        resolvedUrl = rawImg;
      } else {
        final cleanPath = rawImg.startsWith('/') ? rawImg.substring(1) : rawImg;
        resolvedUrl = '$BASE_URL/$cleanPath';
      }
    }

    return OnboardingModel(
      eyebrow: (json['eyebrow'] ?? 'GO JATRA').toString(),
      headline: (json['title'] ?? '').toString(),
      body: (json['description'] ?? '').toString(),
      illustrationId: (json['illustration_id'] ?? 'bike').toString(),
      imageUrl: resolvedUrl,
      tag: (json['tag'] ?? '').toString(),
    );
  }
}
