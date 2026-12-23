import 'package:flutter/material.dart';

class RideServiceModel {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final String eta;
  final double price;
  final double? originalPrice;
  final String? badgeText;
  final Color badgeColor;
  final Color themeColor;
  final int capacity;
  final int tripDurationMinutes;
  final bool isRecommended;
  final String? iconImage;

  const RideServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.eta,
    required this.price,
    this.originalPrice,
    this.badgeText,
    this.badgeColor = const Color(0xFF10B981),
    this.themeColor = const Color(0xFF143F24),
    this.capacity = 1,
    this.tripDurationMinutes = 0,
    this.isRecommended = false,
    this.iconImage,
  });
}
