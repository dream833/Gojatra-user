import 'package:flutter/material.dart';

class RecentSearchModel {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;

  const RecentSearchModel({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.icon,
  });
}
