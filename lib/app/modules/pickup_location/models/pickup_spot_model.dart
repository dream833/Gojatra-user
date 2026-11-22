import 'package:flutter/material.dart';

/// Model representing a selectable pickup spot or landmark
class PickupSpotModel {
  final String id;
  final String title;
  final String subtitle;
  final String distance;
  final IconData icon;
  final bool isRecent;
  final bool isSaved;

  const PickupSpotModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.distance,
    required this.icon,
    this.isRecent = false,
    this.isSaved = false,
  });
}
