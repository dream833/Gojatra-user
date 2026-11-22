import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

enum SavedPlaceType { home, work, gym, heart, star, other }

class SavedPlaceModel {
  final String id;
  final String title;
  final String address;
  final String? landmark;
  final SavedPlaceType type;
  final bool isDefault;

  const SavedPlaceModel({
    required this.id,
    required this.title,
    required this.address,
    this.landmark,
    this.type = SavedPlaceType.other,
    this.isDefault = false,
  });

  IconData get icon {
    switch (type) {
      case SavedPlaceType.home:
        return Iconsax.home_2;
      case SavedPlaceType.work:
        return Iconsax.briefcase;
      case SavedPlaceType.gym:
        return Iconsax.activity;
      case SavedPlaceType.heart:
        return Iconsax.heart;
      case SavedPlaceType.star:
        return Iconsax.star;
      case SavedPlaceType.other:
        return Iconsax.location;
    }
  }

  SavedPlaceModel copyWith({
    String? id,
    String? title,
    String? address,
    String? landmark,
    SavedPlaceType? type,
    bool? isDefault,
  }) {
    return SavedPlaceModel(
      id: id ?? this.id,
      title: title ?? this.title,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      type: type ?? this.type,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
