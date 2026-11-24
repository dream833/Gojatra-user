import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/widgets/location_status_banner.dart';
import 'package:gojtrauser/app/widgets/no_internet_banner.dart';
import '../../../widgets/app_confirmation_dialog.dart';
import '../../bottom_nav/controllers/bottom_nav_controller.dart';
import '../../bottom_nav/views/bottom_nav_view.dart';
import '../controllers/home_controller.dart';
import 'widgets/home_category_rail.dart';
import 'widgets/home_greeting_header.dart';
import 'widgets/home_map_search_card.dart';
import 'widgets/home_offers_section.dart';
import 'widgets/home_shimmer_skeleton.dart';
import 'widgets/home_sub_tabs.dart';
import 'widgets/home_top_bar.dart';
import 'widgets/home_trust_banner.dart';

/// Premium Android Home Screen for GO JATRA Ride-Booking App
/// Built strictly to GO JATRA design specifications:
/// - Base screen: 360 × 800 dp, Page background: #F8F6F0
/// - Font: Manrope throughout
/// - Horizontal page padding: 20 dp
/// - Strict spacing scale: 8, 12, 16, 20, 24, 32 dp
/// - Fixed component heights: category cards 124dp, trust banner 104dp,
///   offer cards 112dp, bottom nav 72dp
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        final bottomNav = Get.find<BottomNavController>();
        if (bottomNav.currentIndex.value != 0) {
          // If on another tab, switch back to Home tab first
          bottomNav.changeTab(0);
          return;
        }

        // When on Home tab, show the premium Exit Confirmation Dialog
        AppConfirmationDialog.showExitDialog(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.background, // Warm ivory #F8F6F0
        bottomNavigationBar: const BottomNavView(),
        body: SafeArea(
          child: Column(
            children: [
              // 1. Top App Bar (GO JATRA Logo Wordmark & Notification Bell)
              const HomeTopBar(),

              // Offline Alert Banner (Visible globally across all tabs)
              const NoInternetBanner(),

              // 2. Scrollable Body Content / Skeleton Shimmer
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const HomeShimmerSkeleton();
                  }

                  final bottomNav = Get.find<BottomNavController>();
                  final currentTab = bottomNav.currentIndex.value;

                  if (currentTab == 1) {
                    return const HomeActivityTab();
                  } else if (currentTab == 2) {
                    return const HomeOffersTab();
                  } else if (currentTab == 3) {
                    return const HomeProfileTab();
                  }

                  return _buildHomeTab();
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // HOME MAIN TAB
  // ===========================================================================
  Widget _buildHomeTab() {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: EdgeInsets.only(top: 4.h, bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Device Location Alert (Visible when location/GPS is OFF)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: const LocationStatusBanner(),
          ),

          // Section 1: Greeting & Current Pickup Location
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: const HomeGreetingHeader(),
          ),

          SizedBox(height: 10.h),

          // Section 2 & 3: Live Map Preview with Floating Search Card (Full-Width Edge-to-Edge like Ola)
          const HomeMapSearchCard(),

          // Spacing to category heading (16 dp)
          SizedBox(height: 16.h),

          // Section 4: "Choose a way to go" Horizontal Carousel
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: const HomeCategoryRail(),
          ),

          SizedBox(height: 18.h),

          // Section 5: Trust Banner ("Reliable rides, clear fares.")
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: const HomeTrustBanner(),
          ),

          SizedBox(height: 20.h),

          // Section 6: "Offers for you" Section
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: const HomeOffersSection(),
          ),

          SizedBox(height: 6.h),
        ],
      ),
    );
  }
}
