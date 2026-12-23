import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/config/appimages.dart';
import '../../../../routes/app_pages.dart';
import '../../../wallet/bindings/wallet_binding.dart';
import '../../../wallet/views/wallet_view.dart';
import '../../controllers/home_controller.dart';

/// Top Bar for Home Screen: GO JATRA Brand Wordmark & Notification Bell
class HomeTopBar extends GetView<HomeController> {
  const HomeTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // GO JATRA logo & wordmark on left
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: 22.h,
                width: 44.w,
                child: Image.asset(
                  AppImages.logoMark,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                'GO JATRA',
                style: TextStyle(
                                    fontSize: 16.5.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),

          // Wallet & Notification Icons on right
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => Get.to(
                  () => const WalletView(),
                  binding: WalletBinding(),
                ),
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 44.w,
                  height: 44.w,
                  child: Center(
                    child: Icon(
                      Iconsax.wallet_3,
                      size: 21.sp,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => Get.toNamed(Routes.NOTIFICATIONS),
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 44.w,
                  height: 44.w,
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Icon(
                          Iconsax.notification,
                          size: 22.sp,
                          color: AppColors.nearBlack,
                        ),
                        // Gold notification indicator dot
                        Positioned(
                          top: 10.h,
                          right: 11.w,
                          child: Container(
                            width: 6.5.w,
                            height: 6.5.w,
                            decoration: BoxDecoration(
                              color: AppColors.champagneGold,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.background,
                                width: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
