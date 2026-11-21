class OnboardingModel {
  final String eyebrow;
  final String headline;
  final String body;
  final String illustrationId;
  final String tag;

  const OnboardingModel({
    required this.eyebrow,
    required this.headline,
    required this.body,
    required this.illustrationId,
    this.tag = '',
  });
}
