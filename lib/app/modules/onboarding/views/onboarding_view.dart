import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/app_typography.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/config/appimages.dart';
import '../controllers/onboarding_controller.dart';
import '../models/onboarding_model.dart';
import 'widgets/onboarding_flat_illustration.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // warm ivory #F7F5EF
      body: SafeArea(
        child: Obx(() {
          return Column(
            children: [
              // 1. Top Bar (Brand Identity & Plain Text "Skip")
              _buildTopBar(),

              // 2. Main Slide Content (Flat & Light Illustrations, Manrope Typography)
              Expanded(
                child: PageView.builder(
                  controller: controller.pageController,
                  itemCount: controller.totalPages,
                  onPageChanged: controller.onPageChanged,
                  itemBuilder: (context, index) {
                    final item = controller.pages[index];
                    return _buildSlideContent(item);
                  },
                ),
              ),

              // 3. Bottom Area: Three Progress Dots & Single Full-Width Forest-Green CTA
              _buildBottomControls(),
            ],
          );
        }),
      ),
    );
  }

  // 1. Top Bar: Brand & Plain Text Skip
  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Brand Logo Mini & Name
          Row(
            children: [
              SizedBox(
                width: 48.w,
                height: 24.h,
                child: Image.asset(
                  AppImages.logoMark,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Iconsax.routing,
                    size: 18.sp,
                    color: AppColors.primary,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'GO ',
                      style: AppTypography.brandTitle(
                        color: AppColors.textPrimary,
                      ).copyWith(fontSize: 18.sp),
                    ),
                    TextSpan(
                      text: 'JATRA',
                      style: AppTypography.brandTitle(
                        color: AppColors.primary,
                      ).copyWith(fontSize: 18.sp),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Plain Text "Skip" (as specified: keep Skip as plain text, not an outlined pill button)
          if (!controller.isLastPage)
            GestureDetector(
              onTap: controller.skip,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
                child: Text(
                  'Skip',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            SizedBox(width: 40.w),
        ],
      ),
    );
  }

  // 2. Slide Content: Flat & Light, No heavy bordered cards
  Widget _buildSlideContent(OnboardingModel item) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          SizedBox(height: 20.h),

          // Dynamic network banner from Admin, or flat fallback illustration
          if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(20.r),
              child: SizedBox(
                width: double.infinity,
                height: 270.h,
                child: Image.network(
                  item.imageUrl!,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 2.2,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) =>
                      OnboardingFlatIllustration(
                        illustrationId: item.illustrationId,
                      ),
                ),
              ),
            )
          else
            OnboardingFlatIllustration(illustrationId: item.illustrationId),

          SizedBox(height: 36.h),

          // Eyebrow label: 13 px / 700
          Text(
            item.eyebrow,
            style: AppTypography.onboardingEyebrow(color: AppColors.primary),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 10.h),

          // Headline: 32 px / 700
          Text(
            item.headline,
            style: AppTypography.onboardingHeadline(color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 14.h),

          // Body: 17 px / 500
          Text(
            item.body,
            style: AppTypography.onboardingBody(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  // 3. Bottom Controls: Three Small Dots & Single Forest-Green Full-Width CTA
  Widget _buildBottomControls() {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Only Three Small Progress Dots (active dot is deep green)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              controller.totalPages,
              (index) {
                final isSelected = controller.currentIndex.value == index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  width: isSelected ? 22.w : 7.w,
                  height: 6.h,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary // Active dot is deep green
                        : const Color(0xFFDCD5C8), // Inactive dot is light warm ivory/grey
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                );
              },
            ),
          ),

          SizedBox(height: 24.h),

          // Single Full-Width Forest-Green CTA Button
          GestureDetector(
            onTap: controller.nextPage,
            child: Container(
              width: double.infinity,
              height: 54.h,
              decoration: BoxDecoration(
                color: AppColors.primary, // One forest-green full-width CTA
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.28),
                    blurRadius: 16.r,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.isLastPage ? 'Get Started' : 'Continue',
                      style: AppTypography.mainButton(
                        color: Colors.white,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Iconsax.arrow_right_3,
                      size: 16.sp,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
