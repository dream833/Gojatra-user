import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/home_controller.dart';
import 'painters/offers_art_painters.dart';

/// Complete Offers & Savings Tab matching GO JATRA visual specification:
/// - "Offers for you" header with "Savings picked for your next ride"
/// - Horizontal filter pills: "All offers", "Rides", "New user"
/// - Featured Hero Offer Card (Deep Forest Green, "NEW USER", "₹75 off your first ride", Copy Code)
/// - Cab Offer Card (Pale Sage, "CAB OFFER", "Save 20% on cab rides", View details)
/// - "More ways to save" Section with Parcel Discount Card
class HomeOffersTab extends GetView<HomeController> {
  const HomeOffersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedFilter = 0.obs;
    final filterLabels = ['All offers', 'Rides', 'New user'];

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Heading & Subtitle
          Text(
            'Offers for you',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.nearBlack,
              letterSpacing: -0.4,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Savings picked for your next ride',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.softSlate,
            ),
          ),

          SizedBox(height: 16.h),

          // 2. Horizontal Filter Pills
          SizedBox(
            height: 38.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filterLabels.length,
              separatorBuilder: (context, index) => SizedBox(width: 10.w),
              itemBuilder: (context, index) {
                return Obx(() {
                  final isSelected = selectedFilter.value == index;
                  return GestureDetector(
                    onTap: () => selectedFilter.value = index,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.deepForestGreen : Colors.transparent,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Center(
                        child: Text(
                          filterLabels[index],
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 13.sp,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                            color: isSelected ? Colors.white : AppColors.nearBlack,
                          ),
                        ),
                      ),
                    ),
                  );
                });
              },
            ),
          ),

          SizedBox(height: 16.h),

          // 3. Featured Major Card: "₹75 off your first ride" (NEW USER)
          Obx(() {
            final filter = selectedFilter.value;
            if (filter == 1) return const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: _buildNewUserHeroCard(context),
            );
          }),

          // 4. Secondary Card: "Save 20% on cab rides" (CAB OFFER)
          Obx(() {
            final filter = selectedFilter.value;
            if (filter == 2) return const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.only(bottom: 24.h),
              child: _buildCabOfferCard(context),
            );
          }),

          // 5. "More ways to save" Section Header
          Text(
            'More ways to save',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.nearBlack,
              letterSpacing: -0.3,
            ),
          ),

          SizedBox(height: 14.h),

          // 6. Parcel Discount Card
          _buildParcelOfferCard(context),
        ],
      ),
    );
  }

  Widget _buildNewUserHeroCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColors.deepForestGreen,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepForestGreen.withOpacity(0.22),
            blurRadius: 16.r,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBadge('NEW USER', const Color(0xFFEAD188), AppColors.nearBlack),
              SizedBox(height: 12.h),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 0.58.sw),
                child: Text(
                  '₹75 off your first ride',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Use code: WELCOME75',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              SizedBox(height: 16.h),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(const ClipboardData(text: 'WELCOME75'));
                  Get.snackbar(
                    'Code Copied!',
                    'WELCOME75 copied to your clipboard.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppColors.softWhite,
                    colorText: AppColors.nearBlack,
                    margin: EdgeInsets.all(16.r),
                    duration: const Duration(seconds: 2),
                  );
                },
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
                  decoration: BoxDecoration(
                    color: AppColors.softWhite,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Iconsax.copy, size: 15.sp, color: AppColors.deepForestGreen),
                      SizedBox(width: 6.w),
                      Text(
                        'Copy code',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepForestGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            right: -6.w,
            bottom: 4.h,
            child: SizedBox(
              width: 96.w,
              height: 96.w,
              child: const CustomPaint(painter: TicketIllustrationPainter()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCabOfferCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: const Color(0xFFE8ECDD),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85), width: 1),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBadge('CAB OFFER', const Color(0xFFE0D8CB), const Color(0xFF5A4632)),
              SizedBox(height: 12.h),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 0.58.sw),
                child: Text(
                  'Save 20% on cab rides',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 18.5.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.nearBlack,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              SizedBox(height: 5.h),
              Text(
                'Valid until 30 Nov • Up to ₹100',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.softSlate,
                ),
              ),
              SizedBox(height: 16.h),
              GestureDetector(
                onTap: () => _showOfferDetailsModal(
                  context,
                  title: 'Save 20% on cab rides',
                  details: 'Get 20% discount up to ₹100 on all Go Mini and Go Sedan bookings. Valid across all city rides until 30 November.',
                ),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View details',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Icon(Icons.chevron_right_rounded, size: 16.sp, color: AppColors.deepForestGreen),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            right: 0,
            bottom: 6.h,
            child: SizedBox(
              width: 82.w,
              height: 70.w,
              child: const CustomPaint(painter: FrontCarIllustrationPainter()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParcelOfferCard(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.showParcelComingSoon(),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: AppColors.warmBeige.withOpacity(0.9), width: 1.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '₹40 off your next parcel',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.nearBlack,
                      letterSpacing: -0.2,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'On city courier orders over ₹150',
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
            SizedBox(width: 12.w),
            SizedBox(
              width: 58.w,
              height: 52.w,
              child: const CustomPaint(painter: ParcelBoxIllustrationPainter()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String label, Color bg, Color textColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6.r)),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 9.5.sp,
          fontWeight: FontWeight.w800,
          color: textColor,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  void _showOfferDetailsModal(BuildContext context, {required String title, required String details}) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(24.r),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontFamily: 'Manrope', fontSize: 18.sp, fontWeight: FontWeight.w700, color: AppColors.nearBlack)),
            SizedBox(height: 10.h),
            Text(details, style: TextStyle(fontFamily: 'Manrope', fontSize: 13.5.sp, fontWeight: FontWeight.w500, color: AppColors.softSlate, height: 1.4)),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForestGreen,
                minimumSize: Size(double.infinity, 48.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
              ),
              child: const Text('Got it', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}
