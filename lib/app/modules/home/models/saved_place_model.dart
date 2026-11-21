import 'package:flutter/material.dart';

class SavedPlaceModel {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String? address;

  const SavedPlaceModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.address,
  });
}
