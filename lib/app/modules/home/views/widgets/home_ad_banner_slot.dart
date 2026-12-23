import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../../../data/services/user_ads_service.dart';
import '../../controllers/home_controller.dart';

class HomeAdBannerSlot extends GetView<HomeController> {
  final String placement;

  const HomeAdBannerSlot({super.key, this.placement = 'home_banner'});

  void _onAdTap(AdBannerItem ad) {
    UserAdsService.instance.trackClick(ad.id);
    if (ad.targetUrl != null && ad.targetUrl!.trim().isNotEmpty) {
      Clipboard.setData(ClipboardData(text: ad.targetUrl!.trim()));
      Get.snackbar(
        ad.sponsorName?.isNotEmpty == true ? ad.sponsorName! : 'Sponsored',
        '${ad.title} — link copied to clipboard.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ads = controller.homeAdBanners;
      if (ads.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              children: [
                Text(
                  'Sponsored',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.softSlate,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 112.h,
            child: PageView.builder(
              itemCount: ads.length,
              onPageChanged: (index) {
                UserAdsService.instance.trackImpressionOnce(ads[index].id);
              },
              itemBuilder: (context, index) {
                final ad = ads[index];
                return GestureDetector(
                  onTap: () => _onAdTap(ad),
                  child: Container(
                    margin: EdgeInsets.only(right: ads.length > 1 ? 6.w : 0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: AppColors.warmBeige),
                      color: Colors.white,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          ad.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: AppColors.stone,
                            alignment: Alignment.center,
                            child: Text(
                              ad.title,
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontWeight: FontWeight.w700,
                                color: AppColors.nearBlack,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 10.w,
                          bottom: 8.h,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.62),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              ad.sponsorName?.isNotEmpty == true
                                  ? '${ad.sponsorName} · Ad'
                                  : 'Ad',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8.h,
                          right: 8.w,
                          child: GestureDetector(
                            onTap: () => controller.dismissAdBanner(ad.id),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              width: 24.w,
                              height: 24.w,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close,
                                size: 15.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}
