import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../widgets/app_shimmer.dart';
import '../../controllers/home_controller.dart';

/// Full-screen skeleton shimmer matching the exact layout of the new HomeView
class HomeShimmerSkeleton extends GetView<HomeController> {
  const HomeShimmerSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 12.h),

            // 1. Greeting & Current Pickup Skeleton
            _buildGreetingAndPickupSkeleton(),

            SizedBox(height: 18.h),

            // 2 & 3. Map Preview & Floating Search Card Skeleton
            _buildMapAndSearchCardSkeleton(),

            SizedBox(height: 24.h),

            // 6. Offers Section Skeleton
            _buildOffersSkeleton(),

            SizedBox(height: 36.h),
          ],
        ),
      ),
    );
  }

  // 1. Greeting & Pickup Skeleton
  Widget _buildGreetingAndPickupSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(width: 220.w, height: 26.h, borderRadius: 6.r),
        SizedBox(height: 10.h),
        Row(
          children: [
            ShimmerBox(width: 9.w, height: 9.w, shape: BoxShape.circle),
            SizedBox(width: 8.w),
            ShimmerBox(width: 140.w, height: 14.h, borderRadius: 4.r),
            SizedBox(width: 6.w),
            ShimmerBox(width: 12.w, height: 12.h, borderRadius: 3.r),
          ],
        ),
      ],
    );
  }

  // 2 & 3. Map & Floating Search Card Skeleton
  Widget _buildMapAndSearchCardSkeleton() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Map Preview Box
        ShimmerBox(width: double.infinity, height: 250.h, borderRadius: 24.r),

        // Floating Search Card Placeholder
        Positioned(
          left: 12.w,
          right: 12.w,
          bottom: -22.h,
          child: Container(
            height: 72.h,
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 16.r,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                ShimmerBox(width: 24.w, height: 24.w, borderRadius: 6.r),
                SizedBox(width: 14.w),
                Container(
                  width: 1.w,
                  height: 36.h,
                  color: const Color(0xFFEBE6DC),
                ),
                SizedBox(width: 16.w),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: 150.w, height: 16.h, borderRadius: 4.r),
                    SizedBox(height: 6.h),
                    ShimmerBox(width: 110.w, height: 12.h, borderRadius: 4.r),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // 6. Offers Section Skeleton
  Widget _buildOffersSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(width: 130.w, height: 18.h, borderRadius: 4.r),
        SizedBox(height: 16.h),
        ShimmerBox(width: double.infinity, height: 64.h, borderRadius: 18.r),
        SizedBox(height: 12.h),
        ShimmerBox(width: double.infinity, height: 64.h, borderRadius: 18.r),
      ],
    );
  }
}
