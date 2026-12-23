import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../controllers/saved_places_controller.dart';
import '../models/saved_place_model.dart';

class SavedPlacesView extends GetView<SavedPlacesController> {
  const SavedPlacesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        leading: IconButton(
          key: const ValueKey('saved_places_back_btn'),
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.nearBlack, size: 20.sp),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Saved Places',
          style: TextStyle(
                        fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.nearBlack,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Iconsax.add_circle, color: AppColors.deepForestGreen, size: 24.sp),
            onPressed: () => controller.openAddPlaceSheet(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader('Primary Places'),
                    SizedBox(height: 10.h),
                    Obx(() => _buildPrimaryPlacesCard(context)),
                    SizedBox(height: 24.h),
                    _buildSectionHeader('Other Saved Places'),
                    SizedBox(height: 10.h),
                    Obx(() => _buildOtherPlacesList(context)),
                  ],
                ),
              ),
            ),
            _buildBottomAddBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
                fontSize: 13.sp,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.5,
        color: AppColors.softSlate,
      ),
    );
  }

  Widget _buildPrimaryPlacesCard(BuildContext context) {
    final home = controller.homePlace;
    final work = controller.workPlace;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildPlaceTile(
            place: home ??
                const SavedPlaceModel(
                  id: 'home_empty',
                  title: 'Home',
                  address: 'Tap to add home address',
                  type: SavedPlaceType.home,
                ),
            isPrimary: true,
          ),
          Divider(
            height: 1,
            thickness: 0.8,
            indent: 52.w,
            color: AppColors.warmBeige.withOpacity(0.7),
          ),
          _buildPlaceTile(
            place: work ??
                const SavedPlaceModel(
                  id: 'work_empty',
                  title: 'Work',
                  address: 'Tap to add work address',
                  type: SavedPlaceType.work,
                ),
            isPrimary: true,
          ),
        ],
      ),
    );
  }

  Widget _buildOtherPlacesList(BuildContext context) {
    final others = controller.otherPlaces;

    if (others.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 36.h, horizontal: 20.w),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.warmBeige.withOpacity(0.7)),
        ),
        child: Column(
          children: [
            Icon(Iconsax.location_slash, size: 38.sp, color: AppColors.softSlate.withOpacity(0.6)),
            SizedBox(height: 12.h),
            Text(
              'No additional saved places yet',
              style: TextStyle(
                                fontSize: 14.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Add your gym, parentsâ€™ house or favorite destinations for 1-tap booking.',
              textAlign: TextAlign.center,
              style: TextStyle(
                                fontSize: 12.5.sp,
                color: AppColors.softSlate,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: others.length,
        separatorBuilder: (_, _) => Divider(
          height: 1,
          thickness: 0.8,
          indent: 52.w,
          color: AppColors.warmBeige.withOpacity(0.7),
        ),
        itemBuilder: (context, index) {
          return _buildPlaceTile(place: others[index], isPrimary: false);
        },
      ),
    );
  }

  Widget _buildPlaceTile({required SavedPlaceModel place, required bool isPrimary}) {
    final isEmpty = place.id.endsWith('_empty');

    return InkWell(
      onTap: () {
        if (isEmpty) {
          controller.openAddPlaceSheet();
        } else {
          controller.openEditPlaceSheet(place);
        }
      },
      borderRadius: BorderRadius.circular(20.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: AppColors.deepForestGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(place.icon, color: AppColors.deepForestGreen, size: 20.sp),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        place.title,
                        style: TextStyle(
                                                    fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.nearBlack,
                        ),
                      ),
                      if (isPrimary && !isEmpty) ...[
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: AppColors.warmBeige.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            'Quick Pin',
                            style: TextStyle(
                                                            fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepForestGreen,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    place.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                                            fontSize: 12.5.sp,
                      color: isEmpty ? AppColors.softSlate.withOpacity(0.7) : AppColors.softSlate,
                      height: 1.3,
                    ),
                  ),
                  if (place.landmark != null && place.landmark!.isNotEmpty) ...[
                    SizedBox(height: 2.h),
                    Text(
                      'â€¢ ${place.landmark}',
                      style: TextStyle(
                                                fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Iconsax.edit, color: AppColors.softSlate, size: 18.sp),
            if (!isEmpty) ...[
              SizedBox(width: 10.w),
              GestureDetector(
                onTap: () {
                  Get.dialog(
                    Center(
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          width: 316.w,
                          padding: EdgeInsets.all(20.r),
                          decoration: BoxDecoration(
                            color: AppColors.warmIvory,
                            borderRadius: BorderRadius.circular(24.r),
                            border: Border.all(
                              color: AppColors.warmBeige,
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.18),
                                blurRadius: 24.r,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 52.r,
                                height: 52.r,
                                decoration: BoxDecoration(
                                  color: Colors.red.shade600.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Iconsax.trash,
                                  color: Colors.red.shade600,
                                  size: 24.sp,
                                ),
                              ),
                              SizedBox(height: 14.h),
                              Text(
                                'Delete Saved Place?',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.nearBlack,
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                'Remove "${place.title}" from your saved places?',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.softSlate,
                                ),
                              ),
                              SizedBox(height: 18.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => Get.back(),
                                      style: OutlinedButton.styleFrom(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 12.h,
                                        ),
                                        side: const BorderSide(
                                          color: AppColors.warmBeige,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14.r),
                                        ),
                                      ),
                                      child: Text(
                                        'Keep',
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.nearBlack,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Get.back();
                                        controller.deletePlace(place.id);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red.shade600,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: EdgeInsets.symmetric(
                                          vertical: 12.h,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14.r),
                                        ),
                                      ),
                                      child: Text(
                                        'Delete',
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.all(4.r),
                  child: Icon(
                    Iconsax.trash,
                    color: Colors.red.shade600,
                    size: 18.sp,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBottomAddBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        border: Border(top: BorderSide(color: AppColors.warmBeige.withOpacity(0.8))),
      ),
      child: ElevatedButton.icon(
        onPressed: () => controller.openAddPlaceSheet(),
        icon: const Icon(Iconsax.add, color: Colors.white),
        label: const Text(
          'Add New Saved Place',
          style: TextStyle(
                        fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.deepForestGreen,
          minimumSize: Size(double.infinity, 52.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
          elevation: 0,
        ),
      ),
    );
  }
}
