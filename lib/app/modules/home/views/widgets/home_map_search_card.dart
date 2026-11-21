import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../data/config/appcolor.dart';
import '../../controllers/home_controller.dart';
import 'home_journey_planner_sheet.dart';
import 'home_map_pin_picker_sheet.dart';
import 'live_map_preview_widget.dart';

/// Live Map Preview with Floating "Where are you going?" Search Card
class HomeMapSearchCard extends GetView<HomeController> {
  const HomeMapSearchCard({super.key});

  @override
  Widget build(BuildContext context) {
    // Total height: Map height (170 dp) + card extension below map (40 dp) = 210 dp
    // Wrapping in a SizedBox of full height ensures Flutter's RenderBox hit-testing
    // accurately captures all clicks on the floating search card without clipping.
    return SizedBox(
      height: 210.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 2. Map Preview: Height 170 dp, Corner radius 24 dp, Light subtle city map
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 170.h,
            child: const LiveMapPreviewWidget(),
          ),

          // Floating Current Location button on top-right of map
          Positioned(
            top: 12.h,
            right: 12.w,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  controller.locateCurrentPosition();
                },
                borderRadius: BorderRadius.circular(20.r),
                child: Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    color: AppColors.softWhite,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.warmBeige.withOpacity(0.9),
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.10),
                        blurRadius: 8.r,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      Icons.my_location_rounded,
                      size: 20.sp,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 3. Destination Search Card: Refined sleek floating card
          Positioned(
            left: 12.w,
            right: 12.w,
            bottom: 0,
            height: 64.h,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  HomeJourneyPlannerSheet.show(context, controller);
                },
                borderRadius: BorderRadius.circular(18.r),
                child: Container(
                  height: 64.h,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: AppColors.softWhite,
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(
                      color: AppColors.warmBeige.withOpacity(0.8),
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 16.r,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Search icon on left (#075B30)
                      Icon(
                        Iconsax.search_normal_1,
                        size: 20.sp,
                        color: AppColors.deepForestGreen,
                      ),

                      SizedBox(width: 12.w),

                      // Vertical divider
                      Container(
                        width: 1.w,
                        height: 30.h,
                        color: AppColors.warmBeige.withOpacity(0.8),
                      ),

                      SizedBox(width: 12.w),

                      // Main & Supporting Text
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Main text: refined Manrope 700, 15.5 sp
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Where are you going?',
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 15.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.nearBlack,
                                  letterSpacing: -0.2,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            SizedBox(height: 1.h),
                            // Supporting text: Manrope 500, 12 sp
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Search a destination',
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.softSlate,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
