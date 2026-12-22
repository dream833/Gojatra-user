import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/home_controller.dart';
import '../../models/promo_offer_model.dart';
import 'painters/offers_art_painters.dart';

/// Complete Dynamic Offers & Savings Tab driven by `/app/api/user/offers/list`
class HomeOffersTab extends GetView<HomeController> {
  const HomeOffersTab({super.key});

  List<PromoOfferModel> _filterOffers(
    List<PromoOfferModel> all,
    int filterIndex,
  ) {
    if (filterIndex == 1) {
      return all.where((o) => !o.isParcelOffer).toList();
    }
    if (filterIndex == 2) {
      return all.where((o) => o.isNewUserOffer).toList();
    }
    return all;
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    Get.snackbar(
      'Code Copied!',
      '$code copied to your clipboard.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.softWhite,
      colorText: AppColors.nearBlack,
      margin: EdgeInsets.all(16.r),
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filterLabels = const ['All offers', 'Rides', 'New user'];
    if (controller.offersForYou.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (controller.offersForYou.isEmpty) {
          controller.fetchLiveOffers();
        }
      });
    }

    return RefreshIndicator(
      color: AppColors.deepForestGreen,
      onRefresh: () => controller.fetchLiveOffers(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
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
                    final isSelected =
                        controller.selectedOfferFilter.value == index;
                    return GestureDetector(
                      onTap: () => controller.selectedOfferFilter.value = index,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.deepForestGreen
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Center(
                          child: Text(
                            filterLabels[index],
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 13.sp,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.nearBlack,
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

            // 3. Dynamic Live Offers List
            Obx(() {
              final allOffers = controller.offersForYou.toList();
              final filtered = _filterOffers(
                allOffers,
                controller.selectedOfferFilter.value,
              );

              if (filtered.isEmpty) {
                return _buildEmptyState();
              }

              final featured = filtered.first;
              final secondaryOffers = filtered.skip(1).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroOfferCard(context, featured),
                  if (secondaryOffers.isNotEmpty) ...[
                    SizedBox(height: 20.h),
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
                    ...secondaryOffers.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final offer = entry.value;
                      return Padding(
                        padding: EdgeInsets.only(bottom: 14.h),
                        child: _buildSecondaryOfferCard(
                          context,
                          offer,
                          idx,
                        ),
                      );
                    }),
                  ],
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: AppColors.warmBeige.withOpacity(0.9),
          width: 1.0,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 52.w,
            height: 52.w,
            decoration: BoxDecoration(
              color: const Color(0xFFEBF2ED),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Icon(
              Iconsax.discount_shape,
              size: 26.sp,
              color: AppColors.deepForestGreen,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'No offers in this category right now',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.nearBlack,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Pull down to refresh or check All offers.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.softSlate,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroOfferCard(BuildContext context, PromoOfferModel offer) {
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
              _buildBadge(
                offer.tag,
                const Color(0xFFEAD188),
                AppColors.nearBlack,
              ),
              SizedBox(height: 12.h),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 0.60.sw),
                child: Text(
                  offer.title,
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
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 0.60.sw),
                child: Text(
                  'Code: ${offer.code} • ${offer.eligibilityHint}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => _copyCode(offer.code),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 9.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softWhite,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.copy,
                            size: 15.sp,
                            color: AppColors.deepForestGreen,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            'Copy ${offer.code}',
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
                  SizedBox(width: 10.w),
                  GestureDetector(
                    onTap: () => _showOfferDetailsModal(context, offer),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 9.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        'Details',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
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

  Widget _buildSecondaryOfferCard(
    BuildContext context,
    PromoOfferModel offer,
    int index,
  ) {
    final isSageStyle = index.isEven;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: isSageStyle ? const Color(0xFFE8ECDD) : AppColors.softWhite,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: AppColors.warmBeige.withOpacity(0.85),
          width: 1,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBadge(
                offer.tag,
                offer.tagBgColor ?? const Color(0xFFE0D8CB),
                offer.tagTextColor ?? const Color(0xFF5A4632),
              ),
              SizedBox(height: 12.h),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 0.62.sw),
                child: Text(
                  offer.title,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.nearBlack,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              SizedBox(height: 5.h),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 0.62.sw),
                child: Text(
                  offer.eligibilityHint,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.softSlate,
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _copyCode(offer.code),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.deepForestGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.copy,
                            size: 13.sp,
                            color: AppColors.deepForestGreen,
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            offer.code,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepForestGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 14.w),
                  GestureDetector(
                    onTap: () => _showOfferDetailsModal(context, offer),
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
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16.sp,
                          color: AppColors.deepForestGreen,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            right: 0,
            bottom: 6.h,
            child: SizedBox(
              width: 78.w,
              height: 68.w,
              child: CustomPaint(
                painter: offer.isParcelOffer
                    ? const ParcelBoxIllustrationPainter()
                    : const FrontCarIllustrationPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color bg, Color textColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6.r),
      ),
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

  void _showOfferDetailsModal(BuildContext context, PromoOfferModel offer) {
    final detailsText = offer.description.isNotEmpty
        ? offer.description
        : offer.eligibilityHint;
    final vehicleLabel =
        offer.vehicleType.isEmpty || offer.vehicleType == 'all'
            ? 'All vehicles'
            : offer.vehicleType.toUpperCase();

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
            _buildBadge(
              offer.tag,
              offer.tagBgColor ?? const Color(0xFFDAE8DE),
              offer.tagTextColor ?? AppColors.deepForestGreen,
            ),
            SizedBox(height: 10.h),
            Text(
              offer.title,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              detailsText,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.softSlate,
                height: 1.4,
              ),
            ),
            SizedBox(height: 14.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                _metaChip('Code: ${offer.code}'),
                _metaChip(offer.savingsSummary),
                _metaChip('Valid on: $vehicleLabel'),
                if (offer.minAmount > 0)
                  _metaChip('Min fare: ₹${offer.minAmount.toInt()}'),
                if (offer.maxDiscount != null && offer.maxDiscount! > 0)
                  _metaChip('Up to: ₹${offer.maxDiscount!.toInt()}'),
              ],
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Get.back();
                      _copyCode(offer.code);
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.deepForestGreen),
                      minimumSize: Size(double.infinity, 48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    child: const Text(
                      'Copy Code',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      _copyCode(offer.code);
                      controller.openDestinationSearch();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepForestGreen,
                      minimumSize: Size(double.infinity, 48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    child: const Text(
                      'Book a Ride',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _metaChip(String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.stone,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.warmBeige),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.nearBlack,
        ),
      ),
    );
  }
}
