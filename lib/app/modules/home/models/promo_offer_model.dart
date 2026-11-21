import 'package:flutter/material.dart';

class PromoOfferModel {
  final String code;
  final String title;
  final String subtitle;
  final String tag;
  final List<Color> gradientColors;
  final IconData icon;
  final Color? cardColor;
  final Color? tagBgColor;
  final Color? tagTextColor;

  const PromoOfferModel({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.gradientColors,
    required this.icon,
    this.cardColor,
    this.tagBgColor,
    this.tagTextColor,
  });
}
