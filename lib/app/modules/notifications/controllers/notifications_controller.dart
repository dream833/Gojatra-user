import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/notification_model.dart';

class NotificationsController extends GetxController {
  final RxInt selectedFilterIndex = 0.obs;

  final RxList<NotificationModel> notifications = <NotificationModel>[
    const NotificationModel(
      id: 'notif_1',
      title: 'Ride Completed & Invoice Ready',
      message: 'Your Go Sedan ride #GJ-84920 with Rajesh Karmakar was successfully completed. Total paid: ₹240 via UPI.',
      time: '10 mins ago',
      type: NotificationType.ride,
      isRead: false,
    ),
    const NotificationModel(
      id: 'notif_2',
      title: 'Flat 25% OFF on Sedan Rides!',
      message: 'Save up to ₹75 on your next 3 intercity or airport trips with code GOSEDAN25.',
      time: '2 hours ago',
      type: NotificationType.promo,
      isRead: false,
    ),
    const NotificationModel(
      id: 'notif_3',
      title: 'Go Jatra Wallet Credited',
      message: '₹200.00 successfully added to your wallet. Current balance: ₹450.00.',
      time: 'Yesterday',
      type: NotificationType.wallet,
      isRead: true,
    ),
    const NotificationModel(
      id: 'notif_4',
      title: 'Safety Feature Enabled',
      message: 'Ride Start PIN verification is active. Share your 4-digit PIN only with your verified captain.',
      time: '2 days ago',
      type: NotificationType.safety,
      isRead: true,
    ),
    const NotificationModel(
      id: 'notif_5',
      title: 'Weekend Special: 15% Cashback',
      message: 'Enjoy 15% cashback credited to your Go Jatra Wallet on all rides booked this Saturday and Sunday.',
      time: '3 days ago',
      type: NotificationType.promo,
      isRead: true,
    ),
  ].obs;

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  List<NotificationModel> get filteredNotifications {
    if (selectedFilterIndex.value == 1) {
      return notifications.where((n) => n.type == NotificationType.ride).toList();
    } else if (selectedFilterIndex.value == 2) {
      return notifications.where((n) => n.type == NotificationType.promo).toList();
    }
    return notifications;
  }

  void setFilter(int index) {
    selectedFilterIndex.value = index;
  }

  void markAsRead(String id) {
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx != -1 && !notifications[idx].isRead) {
      notifications[idx] = notifications[idx].copyWith(isRead: true);
    }
  }

  void markAllAsRead() {
    for (int i = 0; i < notifications.length; i++) {
      notifications[i] = notifications[i].copyWith(isRead: true);
    }
    Get.snackbar(
      'All Read',
      'All notifications marked as read.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF075B30),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void deleteNotification(String id) {
    notifications.removeWhere((n) => n.id == id);
    Get.snackbar(
      'Notification Dismissed',
      'Item removed from notifications list.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF171A18),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void clearAll() {
    notifications.clear();
  }
}
