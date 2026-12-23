import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class PromoOfferModel {
  final int? id;
  final String code;
  final String title;
  final String subtitle;
  final String description;
  final String tag;
  final String targetRole;
  final String vehicleType;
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
  final String? startsAt;
  final String? expiresAt;
  final bool isEligible;
  final String? ineligibleReason;
  final double? calculatedDiscount;

  const PromoOfferModel({
    this.id,
    required this.code,
    required this.title,
    required this.subtitle,
    this.description = '',
    required this.tag,
    this.targetRole = 'user',
    this.vehicleType = 'all',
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
    this.startsAt,
    this.expiresAt,
    this.isEligible = true,
    this.ineligibleReason,
    this.calculatedDiscount,
  });

  bool get isNewUserOffer {
    final combined = '$tag $code $title $subtitle'.toUpperCase();
    return combined.contains('NEW') ||
        combined.contains('FIRST') ||
        combined.contains('WELCOME');
  }

  bool get isParcelOffer {
    final combined = '$tag $vehicleType $title'.toLowerCase();
    return combined.contains('parcel');
  }

  bool isCompatibleWithVehicle(String selectedVehicleSlug) {
    final offerV = vehicleType.trim().toLowerCase();
    if (offerV.isEmpty || offerV == 'all') return true;
    final selectedV = selectedVehicleSlug.trim().toLowerCase();
    if (selectedV.isEmpty) return false;

    const cabFamily = {
      'cab',
      'go_cab',
      'go_mini',
      'go_mini_non_ac',
      'go_ac',
      'go_sedan',
      'go_premier',
      'intercity',
      'corporate',
      'corporate_ride',
    };
    if (offerV == 'cab' || offerV == 'go_cab') {
      return cabFamily.contains(selectedV) ||
          selectedV.startsWith('cab_') ||
          selectedV.startsWith('go_cab_');
    }
    if (offerV == 'bike' || offerV == 'go_bike') {
      return selectedV == 'bike' ||
          selectedV == 'go_bike' ||
          selectedV.startsWith('bike_');
    }
    return offerV == selectedV;
  }

  String get savingsSummary {
    final valueStr = discountValue == discountValue.roundToDouble()
        ? '${discountValue.toInt()}'
        : discountValue.toStringAsFixed(0);
    if (discountType.toLowerCase() == 'percentage') {
      final cap = maxDiscount != null && maxDiscount! > 0
          ? ' up to ₹${maxDiscount!.toInt()}'
          : '';
      return '$valueStr% off$cap';
    }
    return 'Flat ₹$valueStr off';
  }

  String get eligibilityHint {
    final parts = <String>[];
    if (subtitle.trim().isNotEmpty) {
      parts.add(subtitle.trim());
    }
    if (minAmount > 0 && !subtitle.contains('${minAmount.toInt()}')) {
      parts.add('Min ride ₹${minAmount.toInt()}');
    }
    if (maxDiscount != null &&
        maxDiscount! > 0 &&
        discountType.toLowerCase() == 'percentage' &&
        !subtitle.contains('${maxDiscount!.toInt()}')) {
      parts.add('Up to ₹${maxDiscount!.toInt()}');
    }
    if (parts.isEmpty) {
      return savingsSummary;
    }
    return parts.join(' • ');
  }

  factory PromoOfferModel.fromJson(Map<String, dynamic> json) {
    final priceCheck = json['price_check'] as Map<String, dynamic>?;
    final tagText = (json['tag'] ?? '').toString().trim();
    final vType = (json['vehicle_type'] ?? 'all').toString().trim().toLowerCase();
    final isCab = tagText.toUpperCase().contains('CAB') || vType == 'cab';
    final isParcel =
        tagText.toUpperCase().contains('PARCEL') || vType == 'parcel';
    final resolvedTag = tagText.isNotEmpty
        ? tagText.toUpperCase()
        : (isParcel ? 'PARCEL DEAL' : (isCab ? 'CAB OFFER' : 'PROMO'));
    final rawCap = json['max_discount'] ?? json['upto'];

    return PromoOfferModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      code: (json['code'] ?? '').toString().trim(),
      title: (json['title'] ?? '').toString().trim(),
      subtitle: (json['subtitle'] ?? json['description'] ?? '')
          .toString()
          .trim(),
      description: (json['description'] ?? json['subtitle'] ?? '')
          .toString()
          .trim(),
      tag: resolvedTag,
      targetRole: (json['target_role'] ?? 'user').toString().trim(),
      vehicleType: vType.isEmpty ? 'all' : vType,
      cardColor: isCab ? const Color(0xFFF6F0E6) : const Color(0xFFEBF2ED),
      tagBgColor: isCab ? const Color(0xFFEFE4D4) : const Color(0xFFDAE8DE),
      tagTextColor: isCab ? const Color(0xFF7B5226) : const Color(0xFF075B30),
      gradientColors: isCab
          ? const [Color(0xFFF6F0E6), Color(0xFFEBE0D2)]
          : const [Color(0xFFEBF2ED), Color(0xFFDFE9DC)],
      icon: isParcel
          ? Iconsax.box_1
          : (isCab ? Iconsax.car : Iconsax.discount_shape),
      discountType: (json['discount_type'] ?? 'flat').toString(),
      discountValue: double.tryParse('${json['discount_value'] ?? 0}') ?? 0,
      minAmount: double.tryParse('${json['min_amount'] ?? 0}') ?? 0,
      maxAmount: json['max_amount'] != null
          ? double.tryParse('${json['max_amount']}')
          : null,
      maxDiscount: rawCap != null ? double.tryParse('$rawCap') : null,
      startsAt: json['starts_at']?.toString(),
      expiresAt: json['expires_at']?.toString(),
      isEligible: priceCheck == null ? true : priceCheck['is_eligible'] == true,
      ineligibleReason: priceCheck?['reason']?.toString(),
      calculatedDiscount: priceCheck?['discount_amount'] != null
          ? double.tryParse('${priceCheck!['discount_amount']}')
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'title': title,
        'subtitle': subtitle,
        'description': description,
        'tag': tag,
        'target_role': targetRole,
        'vehicle_type': vehicleType,
        'discount_type': discountType,
        'discount_value': discountValue,
        'min_amount': minAmount,
        'max_amount': maxAmount,
        'max_discount': maxDiscount,
        'starts_at': startsAt,
        'expires_at': expiresAt,
      };
}
