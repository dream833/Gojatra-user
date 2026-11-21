import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../widgets/app_shimmer.dart';
import '../../controllers/home_controller.dart';

/// Full-screen skeleton shimmer matching the exact layout of HomeView
class HomeShimmerSkeleton extends GetView<HomeController> {
  const HomeShimmerSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10.h),

            // 1. PICKUP Section Skeleton
            _buildPickupSkeleton(),

            SizedBox(height: 14.h),

            // 2. Hero Destination Card Skeleton
            _buildHeroCardSkeleton(),

            SizedBox(height: 22.h),

            // 3. Saved Places Skeleton
            _buildSavedPlacesSkeleton(),

            SizedBox(height: 22.h),

            // 4. Recent Searches Skeleton
            _buildRecentSearchesSkeleton(),

            SizedBox(height: 18.h),

            // 5. Trust Banner Skeleton
            _buildTrustBannerSkeleton(),

            SizedBox(height: 22.h),

            // 6. Offers Section Skeleton
            _buildOffersSkeleton(),

            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }

  // PICKUP Skeleton
  Widget _buildPickupSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(
          width: 54.w,
          height: 11.h,
          borderRadius: 4.r,
          margin: EdgeInsets.only(left: 4.w, bottom: 6.h),
        ),
        Container(
          width: double.infinity,
          height: 52.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              ShimmerBox(
                width: 10.w,
                height: 10.w,
                shape: BoxShape.circle,
              ),
              SizedBox(width: 12.w),
              ShimmerBox(
                width: 150.w,
                height: 16.h,
                borderRadius: 4.r,
              ),
              const Spacer(),
              ShimmerBox(
                width: 18.w,
                height: 18.w,
                borderRadius: 4.r,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Hero Card Skeleton
  Widget _buildHeroCardSkeleton() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: const Color(0xFF064324).withOpacity(0.85),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(
            width: 220.w,
            height: 24.h,
            borderRadius: 6.r,
            color: Colors.white.withOpacity(0.4),
          ),
          SizedBox(height: 16.h),
          Container(
            width: double.infinity,
            height: 50.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              children: [
                ShimmerBox(
                  width: 20.w,
                  height: 20.w,
                  shape: BoxShape.circle,
                ),
                SizedBox(width: 12.w),
                ShimmerBox(
                  width: 140.w,
                  height: 16.h,
                  borderRadius: 4.r,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Saved Places Skeleton
  Widget _buildSavedPlacesSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(
          width: 120.w,
          height: 18.h,
          borderRadius: 4.r,
        ),
        SizedBox(height: 12.h),
        _buildPlaceCardSkeleton(),
        SizedBox(height: 10.h),
        _buildPlaceCardSkeleton(),
      ],
    );
  }

  Widget _buildPlaceCardSkeleton() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          ShimmerBox(
            width: 24.w,
            height: 24.w,
            borderRadius: 6.r,
          ),
          Container(
            width: 1.w,
            height: 28.h,
            color: const Color(0xFFE5E2D9),
            margin: EdgeInsets.symmetric(horizontal: 14.w),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBox(
                width: 70.w,
                height: 14.h,
                borderRadius: 4.r,
              ),
              SizedBox(height: 6.h),
              ShimmerBox(
                width: 150.w,
                height: 12.h,
                borderRadius: 4.r,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Recent Searches Skeleton
  Widget _buildRecentSearchesSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(
          width: 140.w,
          height: 18.h,
          borderRadius: 4.r,
        ),
        SizedBox(height: 12.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Row(
            children: [
              ShimmerBox(
                width: 22.w,
                height: 22.w,
                borderRadius: 4.r,
              ),
              Container(
                width: 1.w,
                height: 24.h,
                color: const Color(0xFFE5E2D9),
                margin: EdgeInsets.symmetric(horizontal: 14.w),
              ),
              ShimmerBox(
                width: 160.w,
                height: 15.h,
                borderRadius: 4.r,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Trust Banner Skeleton
  Widget _buildTrustBannerSkeleton() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFF064324).withOpacity(0.85),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          ShimmerBox(
            width: 32.w,
            height: 32.w,
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.3),
          ),
          Container(
            width: 1.w,
            height: 28.h,
            color: Colors.white.withOpacity(0.2),
            margin: EdgeInsets.symmetric(horizontal: 12.w),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(
                  width: 140.w,
                  height: 14.h,
                  borderRadius: 4.r,
                  color: Colors.white.withOpacity(0.4),
                ),
                SizedBox(height: 6.h),
                ShimmerBox(
                  width: 170.w,
                  height: 11.h,
                  borderRadius: 4.r,
                  color: Colors.white.withOpacity(0.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Offers Skeleton
  Widget _buildOffersSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ShimmerBox(
              width: 120.w,
              height: 18.h,
              borderRadius: 4.r,
            ),
            ShimmerBox(
              width: 50.w,
              height: 14.h,
              borderRadius: 4.r,
            ),
          ],
        ),
        SizedBox(height: 12.h),
        _buildOfferCardSkeleton(const Color(0xFFEBF2ED)),
        SizedBox(height: 10.h),
        _buildOfferCardSkeleton(const Color(0xFFF6F0E6)),
      ],
    );
  }

  Widget _buildOfferCardSkeleton(Color bgColor) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          ShimmerBox(
            width: 24.w,
            height: 24.w,
            borderRadius: 6.r,
          ),
          Container(
            width: 1.w,
            height: 36.h,
            color: const Color(0xFFCAD8CE),
            margin: EdgeInsets.symmetric(horizontal: 14.w),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBox(
                width: 160.w,
                height: 14.h,
                borderRadius: 4.r,
              ),
              SizedBox(height: 8.h),
              ShimmerBox(
                width: 60.w,
                height: 16.h,
                borderRadius: 5.r,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
