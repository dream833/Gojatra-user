import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/home_controller.dart';
import 'home_map_pin_picker_sheet.dart';
import 'premium_swipe_proceed_button.dart';
import 'uber_location_input_card.dart';

/// Full Modern Uber / Ola / Rapido Journey Planning Screen:
/// - Near full-screen slide-up presentation (0.94 sh)
/// - Back arrow (←) navigation + persona switcher ("👤 For me ▾")
/// - Dual route input card with green dot, dotted line, destination pin, and swap button
/// - Quick action shortcuts: "Set on map", "Home", "Work", "Leave later"
/// - Dynamic real-time destination suggestions (instant one-tap proceed like Uber/Ola)
/// - Ultra-premium tactile swipe-to-proceed button ("Proceed to ride ›››")
class HomeJourneyPlannerSheet extends GetView<HomeController> {
  final bool isChangingPickup;

  const HomeJourneyPlannerSheet({
    super.key,
    this.isChangingPickup = false,
  });

  static void show(
    BuildContext context,
    HomeController controller, {
    bool isChangingPickup = false,
  }) {
    if (Get.isRegistered<SwipeProceedButtonController>()) {
      Get.find<SwipeProceedButtonController>().reset();
    } else {
      Get.put(SwipeProceedButtonController());
    }

    Get.bottomSheet(
      HomeJourneyPlannerSheet(isChangingPickup: isChangingPickup),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    ).then((_) {
      controller.clearSelectedCategory();
      if (Get.isRegistered<SwipeProceedButtonController>()) {
        Get.find<SwipeProceedButtonController>().reset();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pickupTextController =
        TextEditingController(text: controller.pickupLocation.value);
    final dropTextController =
        TextEditingController(text: controller.destinationLocation.value);

    final searchQuery = ''.obs;

    dropTextController.addListener(() {
      searchQuery.value = dropTextController.text.trim().toLowerCase();
    });

    if (!isChangingPickup && dropTextController.text.isNotEmpty) {
      dropTextController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: dropTextController.text.length,
      );
    }

    const allSuggestions = [
      {'title': 'Park Street', 'subtitle': 'Park Street area, Kolkata · 4.8 km', 'full': 'Park Street, Kolkata'},
      {'title': 'Howrah Railway Station', 'subtitle': 'Station Road, Howrah · 8.2 km', 'full': 'Howrah Railway Station'},
      {'title': 'Airport Terminal 2', 'subtitle': 'CCU Netaji Subhash Airport · 14.5 km', 'full': 'Airport Terminal 2, Kolkata'},
      {'title': 'Salt Lake Sector V', 'subtitle': 'IT Hub, Bidhannagar, Kolkata · 3.1 km', 'full': 'Salt Lake Sector V, Kolkata'},
      {'title': 'Victoria Memorial', 'subtitle': 'Queens Way, Maidan, Kolkata · 6.4 km', 'full': 'Victoria Memorial, Kolkata'},
      {'title': 'New Town City Center 2', 'subtitle': 'Rajarhat Main Road, Kolkata · 9.6 km', 'full': 'New Town City Center 2, Kolkata'},
    ];

    void proceedWithRide(String destination) {
      final pickup = pickupTextController.text.trim();
      final drop = destination.trim();
      if (pickup.isNotEmpty && drop.isNotEmpty) {
        controller.pickupLocation.value = pickup;
        controller.destinationLocation.value = drop;
        Get.back();
        controller.openBooking(pickup: pickup, destination: drop);
      }
    }

    return Container(
      height: 0.94.sh,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // Top Drag Handle
            Container(
              margin: EdgeInsets.only(top: 10.h, bottom: 6.h),
              width: 38.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.warmBeige,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),

            // Top Header: Back Arrow (←) + Title + Uber Persona Switcher
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Get.back();
                      controller.clearSelectedCategory();
                    },
                    child: Container(
                      width: 38.w,
                      height: 38.w,
                      decoration: const BoxDecoration(
                        color: AppColors.softWhite,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(Icons.arrow_back_rounded,
                            color: AppColors.nearBlack, size: 20),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'Plan your ride',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.nearBlack,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: AppColors.softWhite,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: AppColors.warmBeige.withOpacity(0.9),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Iconsax.user, size: 13.sp, color: AppColors.nearBlack),
                        SizedBox(width: 4.w),
                        Text(
                          'For me',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.nearBlack,
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Icon(Icons.keyboard_arrow_down_rounded,
                            size: 15.sp, color: AppColors.softSlate),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Search & Suggestions
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Uber / Ola / Rapido Route Input Card
                    UberLocationInputCard(
                      pickupController: pickupTextController,
                      dropController: dropTextController,
                      autofocusDrop: !isChangingPickup,
                      onClearDrop: () {
                        searchQuery.value = '';
                      },
                      onSwap: () {
                        final temp = pickupTextController.text;
                        pickupTextController.text = dropTextController.text;
                        dropTextController.text = temp;
                        controller.pickupLocation.value = pickupTextController.text;
                        controller.destinationLocation.value = dropTextController.text;
                      },
                    ),

                    SizedBox(height: 12.h),

                    // 2. Shortcut Pills Carousel (Set on Map, Home, Work, Later)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          _buildQuickChip(
                            icon: Iconsax.map,
                            label: 'Set on map',
                            isHighlighted: true,
                            onTap: () async {
                              final res = await HomeMapPinPickerSheet.show(
                                context,
                                isPickup: false,
                                initialLocation: dropTextController.text,
                              );
                              if (res != null && res.isNotEmpty) {
                                dropTextController.text = res;
                                controller.destinationLocation.value = res;
                                proceedWithRide(res);
                              }
                            },
                          ),
                          SizedBox(width: 8.w),
                          _buildQuickChip(
                            icon: Iconsax.home_2,
                            label: 'Home',
                            onTap: () {
                              proceedWithRide('Salt Lake Sector 1, Home');
                            },
                          ),
                          SizedBox(width: 8.w),
                          _buildQuickChip(
                            icon: Iconsax.briefcase,
                            label: 'Work',
                            onTap: () {
                              proceedWithRide('Ecospace Business Park, Work');
                            },
                          ),
                          SizedBox(width: 8.w),
                          _buildQuickChip(
                            icon: Iconsax.clock,
                            label: 'Ride later',
                            onTap: () {
                              Get.snackbar(
                                'Ride Later',
                                'Advance scheduling will be confirmed upon ride selection.',
                                snackPosition: SnackPosition.TOP,
                                backgroundColor: AppColors.nearBlack.withOpacity(0.85),
                                colorText: Colors.white,
                                duration: const Duration(seconds: 2),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // 3. Section Title
                    Text(
                      'Recent & Suggested',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.nearBlack,
                      ),
                    ),
                    SizedBox(height: 8.h),

                    // 4. Dynamic Live Suggestions List (Uber/Ola/Rapido style)
                    Obx(() {
                      final query = searchQuery.value;
                      final filtered = allSuggestions.where((item) {
                        if (query.isEmpty) return true;
                        return item['title']!.toLowerCase().contains(query) ||
                            item['subtitle']!.toLowerCase().contains(query);
                      }).toList();

                      return Column(
                        children: [
                          // Custom user-typed query tile if not matching pre-built
                          if (query.isNotEmpty && filtered.isEmpty)
                            InkWell(
                              onTap: () => proceedWithRide(dropTextController.text),
                              borderRadius: BorderRadius.circular(12.r),
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 4.w),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36.w,
                                      height: 36.w,
                                      decoration: BoxDecoration(
                                        color: AppColors.deepForestGreen.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10.r),
                                      ),
                                      child: const Center(
                                        child: Icon(Iconsax.search_normal_1,
                                            size: 16, color: AppColors.deepForestGreen),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Text(
                                        'Search "${dropTextController.text}"',
                                        style: TextStyle(
                                          fontFamily: 'Manrope',
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.nearBlack,
                                        ),
                                      ),
                                    ),
                                    const Icon(Icons.arrow_forward_rounded,
                                        size: 16, color: AppColors.softSlate),
                                  ],
                                ),
                              ),
                            ),

                          // Filtered Suggestion Items (Tap directly proceeds like Uber/Ola)
                          ...filtered.map((item) {
                            return InkWell(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                dropTextController.text = item['full']!;
                                proceedWithRide(item['full']!);
                              },
                              borderRadius: BorderRadius.circular(14.r),
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 9.h, horizontal: 4.w),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36.w,
                                      height: 36.w,
                                      decoration: BoxDecoration(
                                        color: AppColors.stone,
                                        borderRadius: BorderRadius.circular(10.r),
                                      ),
                                      child: Center(
                                        child: Icon(
                                          Iconsax.location,
                                          size: 16.sp,
                                          color: AppColors.softSlate,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['title']!,
                                            style: TextStyle(
                                              fontFamily: 'Manrope',
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.nearBlack,
                                            ),
                                          ),
                                          SizedBox(height: 1.h),
                                          Text(
                                            item['subtitle']!,
                                            style: TextStyle(
                                              fontFamily: 'Manrope',
                                              fontSize: 11.5.sp,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.softSlate,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Iconsax.arrow_up_3,
                                      size: 14.sp,
                                      color: AppColors.softSlate,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),

            // Fixed Bottom Swipe Button ("Proceed to ride ›››")
            Container(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 20.h),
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
              child: PremiumSwipeProceedButton(
                label: 'Proceed to ride',
                onProceed: () {
                  final pickup = pickupTextController.text.trim();
                  final drop = dropTextController.text.trim();
                  if (pickup.isNotEmpty && drop.isNotEmpty) {
                    proceedWithRide(drop);
                  } else if (drop.isEmpty) {
                    Get.snackbar(
                      'Destination required',
                      'Please enter or pick your drop location on the map.',
                      backgroundColor: AppColors.nearBlack.withOpacity(0.85),
                      colorText: Colors.white,
                      snackPosition: SnackPosition.TOP,
                      margin: EdgeInsets.all(16.r),
                      borderRadius: 12.r,
                      duration: const Duration(seconds: 2),
                    );
                    if (Get.isRegistered<SwipeProceedButtonController>()) {
                      Get.find<SwipeProceedButtonController>().reset();
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isHighlighted = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: isHighlighted ? AppColors.stone : AppColors.softWhite,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isHighlighted
                ? AppColors.deepForestGreen.withOpacity(0.3)
                : AppColors.warmBeige.withOpacity(0.85),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14.sp, color: isHighlighted ? AppColors.deepForestGreen : AppColors.nearBlack),
            SizedBox(width: 5.w),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: isHighlighted ? AppColors.deepForestGreen : AppColors.nearBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
