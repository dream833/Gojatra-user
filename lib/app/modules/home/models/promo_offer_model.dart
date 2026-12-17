import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class PromoOfferModel {
  final int? id;
  final String code;
  final String title;
  final String subtitle;
  final String tag;
  final List<Color> gradientColors;
  final IconData icon;
  final Color? cardColor;
  final Color? tagBgColor;
  final Color? tagTextColor;
  final String discountType;
  final double discountValue;
  final double minAmount;
  final double? maxAmount;
  final double? maxDiscount;
  final bool isEligible;
  final String? ineligibleReason;
  final double? calculatedDiscount;

  const PromoOfferModel({
    this.id,
    required this.code,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.gradientColors,
    required this.icon,
    this.cardColor,
    this.tagBgColor,
    this.tagTextColor,
    this.discountType = 'flat',
    this.discountValue = 0,
    this.minAmount = 0,
    this.maxAmount,
    this.maxDiscount,
    this.isEligible = true,
    this.ineligibleReason,
    this.calculatedDiscount,
  });

  factory PromoOfferModel.fromJson(Map<String, dynamic> json) {
    final priceCheck = json['price_check'] as Map<String, dynamic>?;
    final tagText = (json['tag'] ?? 'OFFER').toString().trim();
    final isCab = tagText.contains('CAB') || json['vehicle_type'] == 'cab';

    return PromoOfferModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      code: (json['code'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? json['description'] ?? '').toString(),
      tag: tagText.isEmpty ? 'PROMO' : tagText,
      cardColor: isCab ? const Color(0xFFF6F0E6) : const Color(0xFFEBF2ED),
      tagBgColor: isCab ? const Color(0xFFEFE4D4) : const Color(0xFFDAE8DE),
      tagTextColor: isCab ? const Color(0xFF7B5226) : const Color(0xFF075B30),
      gradientColors: isCab
          ? const [Color(0xFFF6F0E6), Color(0xFFEBE0D2)]
          : const [Color(0xFFEBF2ED), Color(0xFFDFE9DC)],
      icon: isCab ? Iconsax.car : Iconsax.discount_shape,
      discountType: (json['discount_type'] ?? 'flat').toString(),
      discountValue: double.tryParse('${json['discount_value'] ?? 0}') ?? 0,
      minAmount: double.tryParse('${json['min_amount'] ?? 0}') ?? 0,
      maxAmount: json['max_amount'] != null
          ? double.tryParse('${json['max_amount']}')
          : null,
      maxDiscount: json['max_discount'] != null
          ? double.tryParse('${json['max_discount']}')
          : null,
      isEligible: priceCheck == null ? true : priceCheck['is_eligible'] == true,
      ineligibleReason: priceCheck?['reason']?.toString(),
      calculatedDiscount: priceCheck?['discount_amount'] != null
          ? double.tryParse('${priceCheck!['discount_amount']}')
          : null,
    );
  }
}
