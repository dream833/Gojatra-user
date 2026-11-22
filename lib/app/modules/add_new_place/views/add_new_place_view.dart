import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../saved_places/models/saved_place_model.dart';
import '../controllers/add_new_place_controller.dart';

/// Full-Page Add New Place & Edit Saved Place View
/// Strictly 100% `GetView<AddNewPlaceController>`
/// Replaces the bottom sheet with a dedicated full page.
class AddNewPlaceView extends GetView<AddNewPlaceController> {
  const AddNewPlaceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Location Access Card (GPS Auto-Detect & Map Pinning)
                  _buildLocationAccessCard(),

                  SizedBox(height: 20.h),

                  // 2. Select Label Icon
                  _buildSectionTitle('Select Label Icon'),
                  SizedBox(height: 10.h),
                  _buildIconSelector(),

                  SizedBox(height: 20.h),

                  // 3. Quick Suggestions
                  _buildSectionTitle('Quick Suggestions'),
                  SizedBox(height: 10.h),
                  _buildQuickSuggestions(),

                  SizedBox(height: 20.h),

                  // 4. Place Details Form
                  _buildSectionTitle('Place Information'),
                  SizedBox(height: 10.h),
                  _buildFormFields(),
                ],
              ),
            ),
          ),
          _buildBottomActionBar(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: EdgeInsets.only(left: 14.w),
        child: Center(
          child: GestureDetector(
            key: const ValueKey('add_place_back_btn'),
            onTap: () => Get.back(),
            child: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: AppColors.softWhite,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.warmBeige.withOpacity(0.85),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 6.r,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(Icons.arrow_back_rounded, color: AppColors.nearBlack, size: 20),
              ),
            ),
          ),
        ),
      ),
      title: Obx(() {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              controller.isEditing.value ? 'Edit Saved Place' : 'Add New Place',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
              ),
            ),
            Text(
              'Save frequent pickup & drop location',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.softSlate,
              ),
            ),
          ],
        );
      }),
    );
  }

  // 1. Location Access Card
  Widget _buildLocationAccessCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // GPS Location Tile
          Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: AppColors.deepForestGreen.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: const Center(
                  child: Icon(Iconsax.gps, color: AppColors.deepForestGreen, size: 22),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Use Current Location',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.nearBlack,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Auto-detect address via phone GPS',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.softSlate,
                      ),
                    ),
                  ],
                ),
              ),
              Obx(() {
                final isLocating = controller.isLocatingGps.value;
                return SizedBox(
                  height: 36.h,
                  child: ElevatedButton(
                    onPressed: isLocating ? null : () => controller.useCurrentLocation(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForestGreen,
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      elevation: 0,
                    ),
                    child: isLocating
                        ? SizedBox(
                            width: 14.w,
                            height: 14.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            'Detect',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                );
              }),
            ],
          ),

          SizedBox(height: 12.h),
          Divider(color: AppColors.warmBeige.withOpacity(0.7), height: 1.h),
          SizedBox(height: 10.h),

          // Choose on map link
          GestureDetector(
            onTap: () => controller.chooseOnMap(),
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Icon(Iconsax.map_1, color: AppColors.deepForestGreen, size: 18.sp),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    'Or pin precise location on live map',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: AppColors.deepForestGreen, size: 18.sp),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 2. Select Label Icon
  Widget _buildIconSelector() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
      ),
      child: Obx(() {
        final current = controller.selectedType.value;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: controller.availableTypes.map((type) {
            final isSelected = current == type;
            return GestureDetector(
              onTap: () => controller.selectType(type),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.deepForestGreen : AppColors.softWhite,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: isSelected ? AppColors.deepForestGreen : AppColors.warmBeige,
                    width: 1.2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.deepForestGreen.withOpacity(0.24),
                            blurRadius: 8.r,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Icon(
                    _getTypeIcon(type),
                    size: 22.sp,
                    color: isSelected ? Colors.white : AppColors.nearBlack,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      }),
    );
  }

  // 3. Quick Suggestions Chips
  Widget _buildQuickSuggestions() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Obx(() {
        final currentType = controller.selectedType.value;
        return Row(
          children: controller.quickSuggestions.map((item) {
            final name = item['name'] as String;
            final type = item['type'] as SavedPlaceType;
            final isSelected = currentType == type;

            return Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: GestureDetector(
                onTap: () => controller.selectQuickSuggestion(name, type),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.deepForestGreen.withOpacity(0.12)
                        : AppColors.softWhite,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: isSelected ? AppColors.deepForestGreen : AppColors.warmBeige,
                      width: 1.0,
                    ),
                  ),
                  child: Text(
                    name,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12.5.sp,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? AppColors.deepForestGreen : AppColors.nearBlack,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      }),
    );
  }

  // 4. Form Fields
  Widget _buildFormFields() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
      ),
      child: Column(
        children: [
          // Place Name
          _buildInputField(
            controller: controller.placeNameController,
            label: 'Place Name (e.g. Home, Office, Gym)',
            icon: Iconsax.tag,
          ),

          SizedBox(height: 14.h),

          // Full Address
          _buildInputField(
            controller: controller.addressController,
            label: 'Full Address',
            icon: Iconsax.location,
            maxLines: 2,
          ),

          SizedBox(height: 14.h),

          // Landmark
          _buildInputField(
            controller: controller.landmarkController,
            label: 'Landmark (Optional)',
            icon: Iconsax.building,
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.7)),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 14.5.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.nearBlack,
        ),
        decoration: InputDecoration(
          hintText: label,
          hintStyle: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.softSlate,
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: Icon(icon, color: AppColors.deepForestGreen, size: 20.sp),
          ),
          prefixIconConstraints: BoxConstraints(minWidth: 46.w),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        ),
      ),
    );
  }

  // 5. Bottom Action Bar
  Widget _buildBottomActionBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Obx(() => ElevatedButton(
        onPressed: () => controller.savePlace(),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.deepForestGreen,
          minimumSize: Size(double.infinity, 52.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
          elevation: 0,
        ),
        child: Text(
          controller.isEditing.value ? 'Save Changes' : 'Add Place',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      )),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 13.sp,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.5,
        color: AppColors.softSlate,
      ),
    );
  }

  IconData _getTypeIcon(SavedPlaceType type) {
    switch (type) {
      case SavedPlaceType.home: return Iconsax.home_2;
      case SavedPlaceType.work: return Iconsax.briefcase;
      case SavedPlaceType.gym: return Iconsax.activity;
      case SavedPlaceType.heart: return Iconsax.heart;
      case SavedPlaceType.star: return Iconsax.star;
      case SavedPlaceType.other: return Iconsax.location;
    }
  }
}
