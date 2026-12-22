import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/modules/home/views/widgets/home_map_pin_picker_sheet.dart';
import '../controllers/plan_ride_controller.dart';
import 'widgets/plan_ride_route_card.dart';

class PlanRideView extends GetView<PlanRideController> {
  const PlanRideView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Dual Route Input Card (Pickup + Drop + Swap)
                    const PlanRideDualRouteCard(),

                    SizedBox(height: 14.h),

                    // Quick Shortcut Chips (Set on Map, Home, Work, Ride Later)
                    _buildQuickShortcuts(context),

                    SizedBox(height: 18.h),

                    // Dynamic Suggestions Section
                    _buildSuggestionsHeader(),
                    SizedBox(height: 10.h),
                    _buildSuggestionsList(),
                  ],
                ),
              ),
            ),

            // Bottom Confirm / Proceed Bar
            _buildBottomActionBar(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: EdgeInsets.only(left: 14.w),
        child: Center(
          child: GestureDetector(
            key: const ValueKey('plan_ride_back_btn'),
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
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.nearBlack,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
      ),
      title: Text(
        'Plan your ride',
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 18.sp,
          fontWeight: FontWeight.w800,
          color: AppColors.nearBlack,
          letterSpacing: -0.3,
        ),
      ),
      centerTitle: false,
      actions: [
        _buildPersonaSelector(),
        SizedBox(width: 16.w),
      ],
    );
  }

  Widget _buildPersonaSelector() {
    return Obx(() {
      return GestureDetector(
        onTap: () {
          final current = controller.selectedPersona.value;
          controller.selectPersona(current == 'For me' ? 'For someone else' : 'For me');
        },
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 10.h),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: AppColors.softWhite,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColors.warmBeige, width: 1.0),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Iconsax.user, size: 14.sp, color: AppColors.nearBlack),
              SizedBox(width: 6.w),
              Text(
                controller.selectedPersona.value,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.nearBlack,
                ),
              ),
              SizedBox(width: 4.w),
              Icon(Icons.keyboard_arrow_down_rounded, size: 16.sp, color: AppColors.softSlate),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildQuickShortcuts(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildShortcutChip(
            icon: Iconsax.map,
            label: 'Set on map',
            isHighlighted: true,
            onTap: () async {
              final isPickup = controller.isEditingPickup.value;
              final initial = isPickup
                  ? controller.pickupTextController.text
                  : controller.dropTextController.text;
              final res = await HomeMapPinPickerSheet.show(
                context,
                isPickup: isPickup,
                initialLocation: initial,
              );
              if (res != null && res.isNotEmpty) {
                if (isPickup) {
                  controller.pickupTextController.text = res;
                  controller.setEditingPickup(false);
                } else {
                  controller.dropTextController.text = res;
                  controller.proceedToBooking();
                }
              }
            },
          ),
          SizedBox(width: 8.w),
          _buildShortcutChip(
            icon: Iconsax.gps,
            label: 'Use GPS',
            onTap: () => controller.useCurrentGpsLocation(),
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isHighlighted = false,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isHighlighted
              ? AppColors.deepForestGreen.withOpacity(0.12)
              : AppColors.softWhite,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isHighlighted
                ? AppColors.deepForestGreen.withOpacity(0.6)
                : AppColors.warmBeige,
            width: 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15.sp,
              color: isHighlighted ? AppColors.deepForestGreen : AppColors.nearBlack,
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12.5.sp,
                fontWeight: isHighlighted ? FontWeight.w800 : FontWeight.w700,
                color: isHighlighted ? AppColors.deepForestGreen : AppColors.nearBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionsHeader() {
    return Obx(() {
      final isPickup = controller.isEditingPickup.value;
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              isPickup ? 'Choose Pickup Location' : 'Suggested Destinations',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isPickup)
            Obx(() => controller.isLocating.value
                ? SizedBox(
                    width: 14.w,
                    height: 14.w,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : GestureDetector(
                    onTap: () => controller.useCurrentGpsLocation(),
                    child: Text(
                      'Use GPS',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                  )),
        ],
      );
    });
  }

  Widget _buildSuggestionsList() {
    return Obx(() {
      final isPickup = controller.isEditingPickup.value;
      final presets = isPickup ? controller.pickupPresets : controller.dropPresets;
      final predictions = controller.placePredictions;
      final searching = controller.isSearchingPlaces.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (searching)
            const _PlaceSearchSkeleton()
          else if (predictions.isNotEmpty) ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: predictions.length,
              separatorBuilder: (_, __) => Divider(
                height: 1.h,
                thickness: 0.8,
                indent: 48.w,
                color: AppColors.warmBeige.withOpacity(0.7),
              ),
              itemBuilder: (context, index) {
                final pred = predictions[index];
                return ListTile(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  leading: Container(
                    width: 38.w,
                    height: 38.w,
                    decoration: BoxDecoration(
                      color: AppColors.warmBeige.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Iconsax.location,
                        size: 18.sp,
                        color: AppColors.nearBlack,
                      ),
                    ),
                  ),
                  title: Text(
                    pred.mainText.isNotEmpty ? pred.mainText : pred.description,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.nearBlack,
                    ),
                  ),
                  subtitle: pred.secondaryText.isNotEmpty
                      ? Text(
                          pred.secondaryText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.softSlate,
                          ),
                        )
                      : null,
                  trailing: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14.sp,
                    color: AppColors.softSlate.withOpacity(0.7),
                  ),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    controller.selectPrediction(pred);
                  },
                );
              },
            ),
            Divider(
              height: 12.h,
              thickness: 1,
              color: AppColors.warmBeige.withOpacity(0.8),
            ),
          ],
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: presets.length,
            separatorBuilder: (_, __) => Divider(
              height: 1.h,
              thickness: 0.8,
              indent: 48.w,
              color: AppColors.warmBeige.withOpacity(0.7),
            ),
            itemBuilder: (context, index) {
              final item = presets[index];
              final title = item['title'] as String;
              final subtitle = item['subtitle'] as String;
              final isGps = item['isGps'] == true;
              final isMap = item['isMap'] == true;

              return ListTile(
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                leading: Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    color: AppColors.deepForestGreen.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      isMap
                          ? Iconsax.map
                          : isGps
                              ? Icons.my_location_rounded
                              : Iconsax.location,
                      size: 18.sp,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                ),
                title: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nearBlack,
                  ),
                ),
                subtitle: Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.softSlate,
                  ),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14.sp,
                  color: AppColors.softSlate.withOpacity(0.7),
                ),
                onTap: () {
                  HapticFeedback.lightImpact();
                  if (isGps) {
                    controller.useCurrentGpsLocation();
                  } else if (isMap) {
                    controller.openMapPinPicker(context);
                  }
                },
              );
            },
          ),
        ],
      );
    });
  }

  Widget _buildBottomActionBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10.r,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: GestureDetector(
        key: const ValueKey('proceed_to_booking_btn'),
        onTap: () => controller.proceedToBooking(),
        child: Container(
          width: double.infinity,
          height: 52.h,
          decoration: BoxDecoration(
            color: AppColors.deepForestGreen,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepForestGreen.withOpacity(0.28),
                blurRadius: 10.r,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Proceed to Ride Options',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceSearchSkeleton extends StatefulWidget {
  const _PlaceSearchSkeleton();

  @override
  State<_PlaceSearchSkeleton> createState() => _PlaceSearchSkeletonState();
}

class _PlaceSearchSkeletonState extends State<_PlaceSearchSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..repeat(reverse: true);
    _opacityAnimation = Tween<double>(begin: 0.35, end: 0.75).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacityAnimation,
      builder: (context, _) {
        final baseColor = AppColors.warmBeige.withValues(
          alpha: _opacityAnimation.value,
        );
        return Column(
          children: List.generate(4, (index) {
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 10.h),
                  child: Row(
                    children: [
                      Container(
                        width: 38.w,
                        height: 38.w,
                        decoration: BoxDecoration(
                          color: baseColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 13.h,
                              width: index.isEven ? 170.w : 140.w,
                              decoration: BoxDecoration(
                                color: baseColor,
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                            ),
                            SizedBox(height: 7.h),
                            Container(
                              height: 10.h,
                              width: index.isEven ? 220.w : 190.w,
                              decoration: BoxDecoration(
                                color: baseColor,
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (index < 3)
                  Divider(
                    height: 1.h,
                    thickness: 0.8,
                    indent: 48.w,
                    color: AppColors.warmBeige.withValues(alpha: 0.5),
                  ),
              ],
            );
          }),
        );
      },
    );
  }
}
