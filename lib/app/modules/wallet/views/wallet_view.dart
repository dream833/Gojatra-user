import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../controllers/wallet_controller.dart';

class WalletView extends GetView<WalletController> {
  const WalletView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.nearBlack,
            size: 20.sp,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Go Jatra Wallet',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 17.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.nearBlack,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBalanceCard(),
              SizedBox(height: 16.h),
              _buildSectionTitle('Quick Top-up'),
              SizedBox(height: 8.h),
              _buildTopUpCard(),
              SizedBox(height: 16.h),
              _buildSectionTitle('Recent Transactions'),
              SizedBox(height: 8.h),
              Obx(() => _buildTransactionsList()),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 12.sp,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.4,
        color: AppColors.softSlate,
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF075B30), Color(0xFF0A7B42)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF075B30).withOpacity(0.22),
            blurRadius: 12.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(6.r),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(Iconsax.wallet_2, color: Colors.white, size: 18.sp),
              ),
              SizedBox(width: 8.w),
              Text(
                'Available Balance',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Obx(() => Text(
                '₹${controller.walletBalance.value.toStringAsFixed(2)}',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 26.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildTopUpCard() {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 46.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: AppColors.warmIvory,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.warmBeige),
            ),
            child: Row(
              children: [
                Text(
                  '₹',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.nearBlack,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: TextField(
                    controller: controller.amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.nearBlack,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Enter amount',
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            children: controller.presetAmounts.map((amt) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: amt == controller.presetAmounts.last ? 0 : 8.w,
                  ),
                  child: InkWell(
                    onTap: () => controller.selectPreset(amt),
                    borderRadius: BorderRadius.circular(10.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.warmIvory,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(color: AppColors.warmBeige),
                      ),
                      child: Text(
                        '+₹$amt',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepForestGreen,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: ElevatedButton.icon(
              onPressed: controller.topUpWallet,
              icon: Icon(Iconsax.add_circle, size: 18.sp),
              label: Text(
                'Add Money',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsList() {
    if (controller.transactions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 16.w),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
        ),
        child: Column(
          children: [
            Icon(Iconsax.receipt_item, size: 28.sp, color: AppColors.softSlate),
            SizedBox(height: 8.h),
            Text(
              'No transactions yet',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.softSlate,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
      ),
      child: Column(
        children: controller.transactions.map((tx) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            child: Row(
              children: [
                Container(
                  width: 34.r,
                  height: 34.r,
                  decoration: BoxDecoration(
                    color: AppColors.deepForestGreen.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(9.r),
                  ),
                  child: Icon(
                    tx.isCredit ? Iconsax.arrow_down_2 : Iconsax.arrow_up_3,
                    color: AppColors.deepForestGreen,
                    size: 18.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx.title,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.nearBlack,
                        ),
                      ),
                      Text(
                        tx.subtitle,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 11.5.sp,
                          color: AppColors.softSlate,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${tx.isCredit ? '+' : '-'}₹${tx.amount.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w800,
                    color: tx.isCredit
                        ? AppColors.deepForestGreen
                        : Colors.redAccent,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
