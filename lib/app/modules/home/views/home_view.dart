import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../data/config/appimages.dart';
import '../controllers/home_controller.dart';
import '../models/promo_offer_model.dart';
import '../models/saved_place_model.dart';
import 'widgets/hero_topography_painter.dart';
import 'widgets/home_shimmer_skeleton.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5EF), // Warm Ivory base
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top App Bar (GO JATRA logo & Notification bell)
            _buildTopBar(),

            // 2. Scrollable Body Content / Skeleton Shimmer
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const HomeShimmerSkeleton();
                }

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10.h),

                      // PICKUP section
                      _buildPickupSection(),

                      SizedBox(height: 14.h),

                      // "Where are you going?" Hero Destination Card
                      _buildHeroDestinationCard(),

                      SizedBox(height: 22.h),

                      // "Saved places" section (Home, Work)
                      _buildSavedPlacesSection(),

                      SizedBox(height: 22.h),

                      // "Recent searches" section
                      _buildRecentSearchesSection(),

                      SizedBox(height: 18.h),

                      // "Ride with confidence" trust banner
                      _buildTrustBanner(),

                      SizedBox(height: 22.h),

                      // "Offers for you" section
                      _buildOffersSection(),

                      SizedBox(height: 32.h),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // 1. Top App Bar: Brand Logo & Notification Bell with unread dot
  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo & Brand Name
          Row(
            children: [
              SizedBox(
                width: 32.w,
                height: 32.w,
                child: Image.asset(
                  AppImages.logoMark,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF075B30),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        'G',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                'GO JATRA',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0B3019),
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),

          // Notification Bell with Gold Unread Indicator
          GestureDetector(
            onTap: () {
              Get.snackbar(
                'Notifications',
                'You have no new trip updates.',
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.white,
                colorText: const Color(0xFF202522),
                margin: EdgeInsets.all(16.r),
              );
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 38.w,
                  height: 38.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.5),
                  ),
                  child: Icon(
                    Iconsax.notification,
                    size: 24.sp,
                    color: const Color(0xFF075B30),
                  ),
                ),
                Positioned(
                  top: 4.h,
                  right: 4.w,
                  child: Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2AA36), // subtle warm gold notification dot
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFF7F5EF),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 2. PICKUP Section (Eyebrow label & white card with green dot + edit pencil)
  Widget _buildPickupSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 6.h),
          child: Text(
            'PICKUP',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 11.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF5A635B),
              letterSpacing: 1.2,
            ),
          ),
        ),
        Obx(() {
          return GestureDetector(
            onTap: () => _showEditPickupDialog(),
            child: Container(
              width: double.infinity,
              height: 52.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10.r,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Green circular dot
                  Container(
                    width: 10.w,
                    height: 10.w,
                    decoration: const BoxDecoration(
                      color: Color(0xFF075B30),
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Current Pickup Address
                  Expanded(
                    child: Text(
                      controller.pickupLocation.value,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0B3019),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Pencil edit icon
                  Icon(
                    Iconsax.edit_2,
                    size: 18.sp,
                    color: const Color(0xFF075B30),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // 3. "Where are you going?" Hero Destination Card (Deep Forest Green + Topo Lines + White Search Bar)
  Widget _buildHeroDestinationCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF064324), // Rich deep forest green
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064324).withOpacity(0.24),
            blurRadius: 18.r,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: Stack(
          children: [
            // Subtle topographic contours overlay
            Positioned.fill(
              child: CustomPaint(
                painter: HeroTopographyPainter(),
              ),
            ),

            // Card Content
            Padding(
              padding: EdgeInsets.all(20.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Where are you going?',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 26.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // White rounded search destination box
                  GestureDetector(
                    onTap: () => controller.openDestinationSearch(),
                    child: Container(
                      width: double.infinity,
                      height: 50.h,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 10.r,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Iconsax.search_normal_1,
                            size: 19.sp,
                            color: const Color(0xFF636D66),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              'Search destination',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF636D66),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 4. "Saved places" Section (Home & Work white cards with dividers)
  Widget _buildSavedPlacesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Saved places',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF202522),
          ),
        ),
        SizedBox(height: 12.h),

        // Home & Work Cards
        ...controller.savedPlaces.map((place) => _buildSavedPlaceCard(place)),
      ],
    );
  }

  Widget _buildSavedPlaceCard(SavedPlaceModel place) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: GestureDetector(
        onTap: () => controller.selectSavedPlace(place),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8.r,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon
              Icon(
                place.icon,
                color: const Color(0xFF075B30),
                size: 24.sp,
              ),

              // Vertical divider line
              Container(
                width: 1.w,
                height: 28.h,
                color: const Color(0xFFE5E2D9),
                margin: EdgeInsets.symmetric(horizontal: 14.w),
              ),

              // Title & Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.title,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF202522),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      place.subtitle,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF7C837D),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 5. "Recent searches" Section
  Widget _buildRecentSearchesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent searches',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF202522),
          ),
        ),
        SizedBox(height: 12.h),

        ...controller.recentSearches.map((search) {
          return GestureDetector(
            onTap: () => controller.selectRecentSearch(search),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 8.r,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    search.icon,
                    color: const Color(0xFF075B30),
                    size: 22.sp,
                  ),
                  Container(
                    width: 1.w,
                    height: 24.h,
                    color: const Color(0xFFE5E2D9),
                    margin: EdgeInsets.symmetric(horizontal: 14.w),
                  ),
                  Expanded(
                    child: Text(
                      search.title,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF202522),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // 6. "Ride with confidence" Trust Banner
  Widget _buildTrustBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFF064324), // deep forest green banner
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064324).withOpacity(0.18),
            blurRadius: 10.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Shield with Star badge
          Container(
            width: 32.w,
            height: 32.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.12),
            ),
            child: Icon(
              Icons.shield_outlined,
              color: const Color(0xFFE2AA36),
              size: 19.sp,
            ),
          ),

          // Divider
          Container(
            width: 1.w,
            height: 28.h,
            color: Colors.white.withOpacity(0.2),
            margin: EdgeInsets.symmetric(horizontal: 12.w),
          ),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ride with confidence',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Verified captains · Upfront fares',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),

          // "Learn more" link
          GestureDetector(
            onTap: () => controller.showSafetySheet(),
            child: Text(
              'Learn more',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFE8D4B0),
                decoration: TextDecoration.underline,
                decorationColor: const Color(0xFFE8D4B0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 7. "Offers for you" Section (Sage Green & Ivory Tint Cards)
  Widget _buildOffersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Offers for you',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF202522),
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                Get.snackbar(
                  'Offers',
                  'All active discounts are automatically applied at checkout.',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.white,
                  colorText: const Color(0xFF202522),
                  margin: EdgeInsets.all(16.r),
                );
              },
              child: Text(
                'View all',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF075B30),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),

        ...controller.offersForYou.map((offer) => _buildOfferCard(offer)),
      ],
    );
  }

  Widget _buildOfferCard(PromoOfferModel offer) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: offer.cardColor ?? const Color(0xFFEBF2ED),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            // Icon
            Icon(
              offer.icon,
              color: const Color(0xFF075B30),
              size: 24.sp,
            ),

            // Divider
            Container(
              width: 1.w,
              height: 36.h,
              color: const Color(0xFFCAD8CE),
              margin: EdgeInsets.symmetric(horizontal: 14.w),
            ),

            // Text and Badge
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offer.title,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF202522),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: offer.tagBgColor ?? const Color(0xFFDAE8DE),
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                    child: Text(
                      offer.tag,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: offer.tagTextColor ?? const Color(0xFF075B30),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Modal to edit pickup address
  void _showEditPickupDialog() {
    final textController = TextEditingController(text: controller.pickupLocation.value);
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(24.r),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Change Pickup Location',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF202522),
              ),
            ),
            SizedBox(height: 14.h),
            TextField(
              controller: textController,
              autofocus: true,
              style: TextStyle(fontSize: 15.sp, fontFamily: 'Manrope'),
              decoration: InputDecoration(
                hintText: 'Enter pickup area, landmark or street',
                prefixIcon: const Icon(Iconsax.location, color: Color(0xFF075B30)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: Color(0xFFE5E2D9)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: Color(0xFF075B30), width: 1.5),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              ),
            ),
            SizedBox(height: 18.h),
            ElevatedButton(
              onPressed: () {
                if (textController.text.trim().isNotEmpty) {
                  controller.updatePickupLocation(textController.text.trim());
                  Get.back();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF075B30),
                minimumSize: Size(double.infinity, 48.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'Confirm Pickup',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
