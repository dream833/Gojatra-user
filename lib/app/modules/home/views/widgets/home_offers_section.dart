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
        // Section Header Row: Title
        Text(
          'Offers for you',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.nearBlack,
            letterSpacing: -0.2,
          ),
        ),

        SizedBox(height: 12.h),

        // Horizontal Offer Cards (live from backend via controller.offersForYou)
        Obx(() {
          final offers = controller.offersForYou;
          if (offers.isEmpty) {
            return Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: AppColors.softWhite,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: AppColors.warmBeige.withOpacity(0.8),
                  width: 1.0,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Iconsax.discount_shape,
                    size: 18.sp,
                    color: AppColors.deepForestGreen,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      'No active promo offers right now. Check back soon!',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.softSlate,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return SizedBox(
            height: 98.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: offers.length,
              separatorBuilder: (_, _) => SizedBox(width: 10.w),
              itemBuilder: (context, index) {
                final offer = offers[index];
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
                  onTap: () {
                    final bottomNav = Get.find<BottomNavController>();
                    bottomNav.changeTab(2);
                  },
                );
              },
            ),
          );
        }),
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
  final VoidCallback? onTap;

  const HomeOfferCard({
    super.key,
    required this.title,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.tagBgColor,
    required this.tagTextColor,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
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
      ),
    );
  }
}
