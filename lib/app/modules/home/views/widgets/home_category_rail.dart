import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/home_controller.dart';
import 'vehicle_art_icon.dart';

/// "Choose a way to go" Horizontal Category Discovery Rail
/// Compact, sleek, high-end design:
/// - Cards: 88 × 96 dp, Gap: 10 dp, Radius: 16 dp
/// - Unselected: Stone background (#F0EDE5), Deep green vector icon, Near black text
/// - Selected: Deep forest green (#075B30), White icon & text, Gold pill at top: "Recommended"
class HomeCategoryRail extends GetView<HomeController> {
  const HomeCategoryRail({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Heading: Manrope 700, 16 sp
        Text(
          'Choose a way to go',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.nearBlack,
            letterSpacing: -0.2,
          ),
        ),

        SizedBox(height: 10.h),

        // Horizontal Carousel (no visible scrollbar, compact height)
        SizedBox(
          height: 98.h,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: List.generate(controller.categories.length, (index) {
                final cat = controller.categories[index];
                return Padding(
                  padding: EdgeInsets.only(
                    right: index < controller.categories.length - 1 ? 10.w : 0,
                  ),
                  child: Obx(() {
                    final isSelected = controller.selectedCategoryIndex.value == index;

                    return GestureDetector(
                      onTap: () {
                        controller.selectCategory(index);
                        if (cat.id != 'parcel') {
                          controller.openDestinationSearch();
                        }
                      },
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        width: 88.w,
                        height: 96.h,
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.deepForestGreen // Selected: #075B30
                              : AppColors.stone, // Default: #F0EDE5
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.deepForestGreen
                                : AppColors.warmBeige,
                            width: 1.0,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.deepForestGreen.withOpacity(0.20),
                                    blurRadius: 8.r,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          children: [
                            // Gold pill at top: "Recommended" (Fill: #EAD188, Text: #075B30)
                            SizedBox(
                              height: 15.h,
                              child: (isSelected && cat.badgeText != null)
                                  ? Container(
                                      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEAD188), // Spec gold fill #EAD188
                                        borderRadius: BorderRadius.circular(6.r),
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          cat.badgeText!,
                                          style: TextStyle(
                                            fontFamily: 'Manrope',
                                            fontSize: 7.5.sp,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.deepForestGreen,
                                            letterSpacing: -0.1,
                                          ),
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),

                            // Centered SVG line illustration for vehicle
                            Expanded(
                              child: Center(
                                child: VehicleArtIcon(
                                  id: cat.id,
                                  color: isSelected ? Colors.white : AppColors.deepForestGreen,
                                  size: 28.sp,
                                ),
                              ),
                            ),

                            // Category Label (e.g. "Go Bike", "Go Mini", "Go Sedan")
                            SizedBox(
                              height: 16.h,
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    cat.name,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      fontSize: 11.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected ? Colors.white : AppColors.nearBlack,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}
