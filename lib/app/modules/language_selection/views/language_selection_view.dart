import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/app_typography.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/config/appimages.dart';
import 'package:gojtrauser/app/data/services/language_service.dart';
import '../controllers/language_selection_controller.dart';

/// Language Selection Screen
/// Shown on app launch (before Onboarding) and accessible from Profile.
/// Strictly 100% GetView (< 500 lines).
class LanguageSelectionView extends GetView<LanguageSelectionController> {
  const LanguageSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: GetBuilder<LanguageSelectionController>(
          builder: (_) => Column(
            children: [
              _buildTopBar(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'language_eyebrow'.tr,
                        style: AppTypography.welcomeLabel(
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'choose_language_title'.tr,
                        style: AppTypography.onboardingHeadline(
                          color: AppColors.nearBlack,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'choose_language_subtitle'.tr,
                        style: AppTypography.cardDetails(
                          color: AppColors.softSlate,
                          fontSize: 13.5.sp,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      _buildLanguageGrid(),
                    ],
                  ),
                ),
              ),
              _buildBottomCta(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
      child: Row(
        children: [
          Obx(() {
            if (!controller.isFromProfile.value) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    color: AppColors.softWhite,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.warmBeige.withOpacity(0.85),
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 18.sp,
                    color: AppColors.nearBlack,
                  ),
                ),
              ),
            );
          }),
          Image.asset(
            AppImages.logoMark,
            height: 28.h,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Icon(
              Iconsax.global,
              color: AppColors.deepForestGreen,
              size: 24.sp,
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            'GO JATRA',
            style: AppTypography.logoWordmark(color: AppColors.nearBlack),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageGrid() {
    return Obx(() {
      final selectedCode = controller.pendingCode.value;
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: controller.languages.length,
        separatorBuilder: (_, _) => SizedBox(height: 10.h),
        itemBuilder: (context, index) {
          final option = controller.languages[index];
          final isSelected = option.code == selectedCode;
          return _buildLanguageTile(option, isSelected);
        },
      );
    });
  }

  Widget _buildLanguageTile(LanguageOption option, bool isSelected) {
    return GestureDetector(
      onTap: () => controller.pickLanguage(option),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.softWhite,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: isSelected
                ? AppColors.deepForestGreen
                : AppColors.warmBeige.withOpacity(0.85),
            width: isSelected ? 1.6.w : 1.0.w,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isSelected ? 0.05 : 0.02),
              blurRadius: 10.r,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42.r,
              height: 42.r,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.deepForestGreen
                    : AppColors.stone,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: Text(
                  option.nativeName.characters.first.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? Colors.white : AppColors.nearBlack,
                  ),
                ),
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          option.name,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.nearBlack,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (option.code == 'en') ...[
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.champagneGold.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            'default_badge'.tr,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF8C6D23),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '${option.nativeName} • ${option.regionHint}',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.softSlate,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: 10.w),
            Container(
              width: 22.r,
              height: 22.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? AppColors.deepForestGreen
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AppColors.deepForestGreen
                      : AppColors.warmBeige,
                  width: 1.8.w,
                ),
              ),
              child: isSelected
                  ? Icon(
                      Icons.check_rounded,
                      size: 14.sp,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomCta() {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(
            color: AppColors.warmBeige.withOpacity(0.6),
            width: 0.8,
          ),
        ),
      ),
      child: Obx(() {
        final label = controller.isFromProfile.value
            ? 'save_language'.tr
            : 'continue'.tr;
        return GestureDetector(
          onTap: () => controller.confirmSelection(),
          child: Container(
            width: double.infinity,
            height: 54.h,
            decoration: BoxDecoration(
              color: AppColors.deepForestGreen,
              borderRadius: BorderRadius.circular(18.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.deepForestGreen.withOpacity(0.16),
                  blurRadius: 12.r,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                label,
                style: AppTypography.primaryButton(color: Colors.white),
              ),
            ),
          ),
        );
      }),
    );
  }
}
