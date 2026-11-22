import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

enum NotificationType { ride, promo, wallet, safety, system }

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String time;
  final NotificationType type;
  final bool isRead;
  final String? actionRoute;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    this.isRead = false,
    this.actionRoute,
  });

  IconData get icon {
    switch (type) {
      case NotificationType.ride:
        return Iconsax.car;
      case NotificationType.promo:
        return Iconsax.discount_shape;
      case NotificationType.wallet:
        return Iconsax.wallet_3;
      case NotificationType.safety:
        return Iconsax.shield_tick;
      case NotificationType.system:
        return Iconsax.notification;
    }
  }

  Color get badgeColor {
    switch (type) {
      case NotificationType.ride:
        return const Color(0xFF075B30);
      case NotificationType.promo:
        return const Color(0xFFC9A55A);
      case NotificationType.wallet:
        return const Color(0xFF159447);
      case NotificationType.safety:
        return const Color(0xFF2E7D32);
      case NotificationType.system:
        return const Color(0xFF656B66);
    }
  }

  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    String? time,
    NotificationType? type,
    bool? isRead,
    String? actionRoute,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      time: time ?? this.time,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      actionRoute: actionRoute ?? this.actionRoute,
    );
  }
}
