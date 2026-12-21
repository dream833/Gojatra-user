import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../../bottom_nav/controllers/bottom_nav_controller.dart';
import '../../controllers/home_controller.dart';

/// "Offers for you" Section with horizontal offer cards
/// Card: Width 220 dp, Height 112 dp, Radius 18 dp, Gap 12 dp
class HomeOffersSection extends GetView<HomeController> {
  const HomeOffersSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header Row: Title & View all action
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                'Offers for you',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.nearBlack,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                final bottomNav = Get.find<BottomNavController>();
                bottomNav.changeTab(2); // Switch to Offers Tab
              },
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h), // Touch target >= 48 dp
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View all',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16.sp,
                      color: AppColors.deepForestGreen,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 12.h),

        // Horizontal Offer Cards (live from backend via controller.offersForYou)
        SizedBox(
          height: 98.h,
          child: Obx(
            () => ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: controller.offersForYou.length,
              separatorBuilder: (_, __) => SizedBox(width: 10.w),
              itemBuilder: (context, index) {
                final offer = controller.offersForYou[index];
                return HomeOfferCard(
                  title: offer.title,
                  label: offer.tag,
                  icon: offer.icon,
                  backgroundColor:
                      offer.cardColor ?? const Color(0xFFE8ECDD),
                  tagBgColor:
                      offer.tagBgColor ?? const Color(0xFFD6DEC9),
                  tagTextColor:
                      offer.tagTextColor ?? AppColors.deepForestGreen,
                  iconColor:
                      offer.tagTextColor ?? AppColors.deepForestGreen,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Reusable individual offer card (Width 220 dp, Height 112 dp, Radius 18 dp)
class HomeOfferCard extends GetView {
  final String title;
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color tagBgColor;
  final Color tagTextColor;
  final Color iconColor;

  const HomeOfferCard({
    super.key,
    required this.title,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.tagBgColor,
    required this.tagTextColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200.w, // Refined width 200 dp
      height: 94.h, // Refined height 94 dp
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.8), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Offer Tag
              Container(
                padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: tagBgColor,
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 8.5.sp,
                    fontWeight: FontWeight.w800,
                    color: tagTextColor,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              // Line Icon
              Icon(
                icon,
                size: 18.sp,
                color: iconColor,
              ),
            ],
          ),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.nearBlack,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
