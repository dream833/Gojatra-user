/// Category shortcut discovery model for Go Jatra
class WayToGoCategory {
  final String id;
  final String name;
  final String? badgeText;
  final bool isRecommended;

  const WayToGoCategory({
    required this.id,
    required this.name,
    this.badgeText,
    this.isRecommended = false,
  });
}
