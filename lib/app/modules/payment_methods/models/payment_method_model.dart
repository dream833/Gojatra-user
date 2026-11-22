import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

enum PaymentType { wallet, upi, card, cash }

class PaymentMethodModel {
  final String id;
  final PaymentType type;
  final String title;
  final String subtitle;
  final String? iconAsset;
  final IconData? iconData;
  final bool isDefault;
  final double? balance;

  const PaymentMethodModel({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    this.iconAsset,
    this.iconData,
    this.isDefault = false,
    this.balance,
  });

  IconData get fallbackIcon {
    if (iconData != null) return iconData!;
    switch (type) {
      case PaymentType.wallet:
        return Iconsax.wallet_3;
      case PaymentType.upi:
        return Iconsax.scan_barcode;
      case PaymentType.card:
        return Iconsax.card;
      case PaymentType.cash:
        return Iconsax.money;
    }
  }

  PaymentMethodModel copyWith({
    String? id,
    PaymentType? type,
    String? title,
    String? subtitle,
    String? iconAsset,
    IconData? iconData,
    bool? isDefault,
    double? balance,
  }) {
    return PaymentMethodModel(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      iconAsset: iconAsset ?? this.iconAsset,
      iconData: iconData ?? this.iconData,
      isDefault: isDefault ?? this.isDefault,
      balance: balance ?? this.balance,
    );
  }
}
