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
            fontSize: 18.sp,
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
                    fontSize: 12.5.sp,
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
        child: Column(
          children: [
            _buildFilterTabs(),
            SizedBox(height: 10.h),
            Expanded(
              child: Obx(() {
                final items = controller.filteredNotifications;
                if (items.isEmpty) {
                  return _buildEmptyState();
                }
                return ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _buildNotificationCard(item);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    final tabs = ['All', 'Rides', 'Offers & Promos'];

    return Container(
      height: 42.h,
      margin: EdgeInsets.symmetric(horizontal: 18.w, vertical: 6.h),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          return Obx(() {
            final isSel = controller.selectedFilterIndex.value == index;
            return GestureDetector(
              onTap: () => controller.setFilter(index),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: isSel ? AppColors.deepForestGreen : AppColors.softWhite,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: isSel ? AppColors.deepForestGreen : AppColors.warmBeige.withOpacity(0.8),
                  ),
                  boxShadow: isSel
                      ? [
                          BoxShadow(
                            color: AppColors.deepForestGreen.withOpacity(0.2),
                            blurRadius: 8.r,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13.sp,
                    fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                    color: isSel ? Colors.white : AppColors.softSlate,
                  ),
                ),
              ),
            );
          });
        },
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
        padding: EdgeInsets.only(right: 20.w),
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Icon(Iconsax.trash, color: Colors.white, size: 22.sp),
      ),
      child: InkWell(
        onTap: () => controller.markAsRead(item.id),
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: item.isRead ? AppColors.softWhite : Colors.white,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: item.isRead
                  ? AppColors.warmBeige.withOpacity(0.7)
                  : AppColors.deepForestGreen.withOpacity(0.4),
              width: item.isRead ? 1.0 : 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(item.isRead ? 0.02 : 0.04),
                blurRadius: 10.r,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                decoration: BoxDecoration(
                  color: item.badgeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(item.icon, color: item.badgeColor, size: 20.sp),
              ),
              SizedBox(width: 14.w),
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
                              fontSize: 14.5.sp,
                              fontWeight: item.isRead ? FontWeight.w700 : FontWeight.w800,
                              color: AppColors.nearBlack,
                            ),
                          ),
                        ),
                        if (!item.isRead) ...[
                          Container(
                            width: 8.r,
                            height: 8.r,
                            decoration: const BoxDecoration(
                              color: AppColors.champagneGold,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 6.w),
                        ],
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      item.message,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.softSlate,
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            item.time,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 11.sp,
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
                            fontSize: 10.sp,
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
