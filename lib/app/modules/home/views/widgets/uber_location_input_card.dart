import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';

/// Uber / Ola / Rapido style Dual Location Input Card:
/// - Green circle (Pickup) connected via vertical dotted line to Deep Green square (Drop)
/// - Two text fields with clean typography, clear buttons (✕), and hints
/// - Swap button (⇅) on right side to invert pickup and destination
class UberLocationInputCard extends GetView {
  final TextEditingController pickupController;
  final TextEditingController dropController;
  final VoidCallback onSwap;
  final VoidCallback? onClearDrop;
  final bool autofocusDrop;

  const UberLocationInputCard({
    super.key,
    required this.pickupController,
    required this.dropController,
    required this.onSwap,
    this.onClearDrop,
    this.autofocusDrop = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.warmBeige.withOpacity(0.85),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Visual Indicators: Green circle -> Dotted line -> Deep green square
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10.w,
                height: 10.w,
                decoration: const BoxDecoration(
                  color: AppColors.freshGreen,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(height: 3.h),
              Container(width: 2.w, height: 4.h, color: AppColors.warmBeige),
              SizedBox(height: 3.h),
              Container(width: 2.w, height: 4.h, color: AppColors.warmBeige),
              SizedBox(height: 3.h),
              Container(width: 2.w, height: 4.h, color: AppColors.warmBeige),
              SizedBox(height: 3.h),
              Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: AppColors.deepForestGreen,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ],
          ),

          SizedBox(width: 12.w),

          // Text Inputs
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pickup row
                TextField(
                  controller: pickupController,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.nearBlack,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter pickup location',
                    hintStyle: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 13.5.sp,
                      color: AppColors.softSlate,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 4.h),
                  ),
                ),

                // Subtle divider
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.h),
                  child: Divider(
                    height: 1.h,
                    thickness: 1,
                    color: AppColors.warmBeige.withOpacity(0.6),
                  ),
                ),

                // Destination row with clear button
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: dropController,
                        autofocus: autofocusDrop,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.nearBlack,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Where are you going?',
                          hintStyle: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.softSlate,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 4.h),
                        ),
                      ),
                    ),
                    if (dropController.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          dropController.clear();
                          onClearDrop?.call();
                        },
                        child: Container(
                          padding: EdgeInsets.all(4.r),
                          child: Icon(
                            Icons.cancel,
                            size: 16.sp,
                            color: AppColors.softSlate,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: 8.w),

          // Swap Button (⇅)
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              onSwap();
            },
            child: Container(
              width: 34.w,
              height: 34.w,
              decoration: BoxDecoration(
                color: AppColors.stone,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.warmBeige.withOpacity(0.9),
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.swap_vert_rounded,
                  size: 20,
                  color: AppColors.deepForestGreen,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
