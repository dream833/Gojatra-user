import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../controllers/notifications_controller.dart';
import '../models/notification_model.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.nearBlack, size: 20.sp),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Notifications',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 16.5.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.nearBlack,
          ),
        ),
        centerTitle: true,
        actions: [
          Obx(() {
            if (controller.unreadCount > 0) {
              return TextButton(
                onPressed: () => controller.markAllAsRead(),
                child: Text(
                  'Mark all read',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepForestGreen,
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final items = controller.notifications;
          if (items.isEmpty) {
            return _buildEmptyState();
          }
          return ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            itemCount: items.length,
            separatorBuilder: (_, _) => SizedBox(height: 9.h),
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildNotificationCard(item);
            },
          );
        }),
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel item) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => controller.deleteNotification(item.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 18.w),
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Icon(Iconsax.trash, color: Colors.white, size: 20.sp),
      ),
      child: InkWell(
        onTap: () => controller.markAsRead(item.id),
        borderRadius: BorderRadius.circular(15.r),
        child: Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: item.isRead ? AppColors.softWhite : Colors.white,
            borderRadius: BorderRadius.circular(15.r),
            border: Border.all(
              color: item.isRead
                  ? AppColors.warmBeige.withOpacity(0.7)
                  : AppColors.deepForestGreen.withOpacity(0.35),
              width: item.isRead ? 1.0 : 1.15,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(item.isRead ? 0.015 : 0.03),
                blurRadius: 8.r,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: item.badgeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(11.r),
                ),
                child: Icon(item.icon, color: item.badgeColor, size: 17.sp),
              ),
              SizedBox(width: 11.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 13.sp,
                              fontWeight: item.isRead ? FontWeight.w700 : FontWeight.w800,
                              color: AppColors.nearBlack,
                            ),
                          ),
                        ),
                        if (!item.isRead) ...[
                          Container(
                            width: 6.5.r,
                            height: 6.5.r,
                            decoration: const BoxDecoration(
                              color: AppColors.champagneGold,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 4.w),
                        ],
                      ],
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      item.message,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.softSlate,
                        height: 1.32,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            item.time,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.softSlate.withOpacity(0.7),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Swipe to dismiss',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.softSlate.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(22.r),
              decoration: BoxDecoration(
                color: AppColors.deepForestGreen.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Iconsax.notification_status, size: 48.sp, color: AppColors.deepForestGreen),
            ),
            SizedBox(height: 18.h),
            Text(
              'No Notifications',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'You are all caught up! Updates regarding your rides, offers and wallet will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.sp,
                color: AppColors.softSlate,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
