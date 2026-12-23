import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../controllers/pickup_location_controller.dart';
import '../models/pickup_spot_model.dart';
import 'widgets/pickup_quick_action_tiles.dart';

/// Full-page Pickup Location Selection Screen.
/// Strictly adheres to 100% GetView pattern (< 500 lines).
class PickupLocationView extends GetView<PickupLocationController> {
  const PickupLocationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.nearBlack,
            size: 20.sp,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Pickup Location',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.nearBlack,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input Header
            _buildSearchHeader(context),

            // Scrollable Search & Suggestions Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quick Action Tiles & Saved Places
                    const PickupQuickActionTiles(),

                    SizedBox(height: 20.h),

                    // Nearby & Recommended Pickup Spots
                    _buildPickupListHeader(),
                    SizedBox(height: 10.h),
                    _buildPickupSpotsList(),

                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // SEARCH INPUT HEADER
  // ===========================================================================
  Widget _buildSearchHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(18.w, 6.h, 18.w, 14.h),
      decoration: BoxDecoration(
        color: AppColors.warmIvory,
        border: Border(
          bottom: BorderSide(
            color: AppColors.warmBeige.withOpacity(0.6),
            width: 1.0,
          ),
        ),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: AppColors.deepForestGreen.withOpacity(0.4),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10.r,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Green Pickup Dot
            Container(
              width: 10.r,
              height: 10.r,
              decoration: const BoxDecoration(
                color: Color(0xFF159447),
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 12.w),
            // Text Input Field
            Expanded(
              child: TextField(
                controller: controller.pickupSearchController,
                autofocus: false,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.nearBlack,
                ),
                decoration: InputDecoration(
                  hintText: 'Search pickup point or landmark',
                  hintStyle: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.softSlate.withOpacity(0.8),
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                ),
              ),
            ),
            // Clear Query Button
            Obx(() {
              if (controller.searchQuery.value.isNotEmpty) {
                return GestureDetector(
                  onTap: () => controller.clearSearch(),
                  child: Container(
                    padding: EdgeInsets.all(4.r),
                    decoration: const BoxDecoration(
                      color: AppColors.stone,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16.sp,
                      color: AppColors.softSlate,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // POPULAR & NEARBY PICKUP SPOTS LIST
  // ===========================================================================
  Widget _buildPickupListHeader() {
    return Obx(() {
      final isSearching = controller.searchQuery.value.isNotEmpty;
      return Text(
        isSearching ? 'Search Results' : 'Nearby Pickup Spots',
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 13.sp,
          fontWeight: FontWeight.w800,
          color: AppColors.softSlate,
          letterSpacing: 0.5,
        ),
      );
    });
  }

  Widget _buildPickupSpotsList() {
    return Obx(() {
      if (controller.isLoadingSpots.value && controller.filteredSpots.isEmpty) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 20.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColors.warmBeige, width: 1.0),
          ),
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.deepForestGreen,
            ),
          ),
        );
      }

      final spots = controller.filteredSpots;

      if (spots.isEmpty) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 36.h, horizontal: 20.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColors.warmBeige, width: 1.0),
          ),
          child: Column(
            children: [
              Icon(Iconsax.location_slash, size: 38.sp, color: AppColors.softSlate),
              SizedBox(height: 12.h),
              Text(
                'No pickup points found',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.nearBlack,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Try searching with a different landmark or area name.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12.5.sp,
                  color: AppColors.softSlate,
                ),
              ),
            ],
          ),
        );
      }

      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: AppColors.warmBeige, width: 1.0),
        ),
        child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: spots.length,
          separatorBuilder: (context, index) => Divider(
            height: 1,
            thickness: 0.8,
            indent: 52.w,
            color: AppColors.warmBeige.withOpacity(0.7),
          ),
          itemBuilder: (context, index) {
            final spot = spots[index];
            return _buildSpotItemTile(spot);
          },
        ),
      );
    });
  }

  Widget _buildSpotItemTile(PickupSpotModel spot) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => controller.selectSpot(spot),
        borderRadius: BorderRadius.circular(18.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: const BoxDecoration(
                  color: AppColors.stone,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  spot.icon,
                  color: AppColors.deepForestGreen,
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      spot.title,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.nearBlack,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      spot.subtitle,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.softSlate,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              Text(
                spot.distance,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.softSlate.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
