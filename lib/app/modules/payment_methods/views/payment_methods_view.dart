import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../controllers/payment_methods_controller.dart';
import '../models/payment_method_model.dart';

class PaymentMethodsView extends GetView<PaymentMethodsController> {
  const PaymentMethodsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.nearBlack, size: 20.sp),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Payment & Wallets',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.nearBlack,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWalletCard(),
              SizedBox(height: 24.h),
              _buildSectionHeader('UPI Payment'),
              SizedBox(height: 10.h),
              Obx(() => _buildUpiCard()),
              SizedBox(height: 24.h),
              _buildSectionHeader('Credit & Debit Cards'),
              SizedBox(height: 10.h),
              Obx(() => _buildCardsContainer()),
              SizedBox(height: 24.h),
              _buildSectionHeader('Pay on Delivery'),
              SizedBox(height: 10.h),
              Obx(() => _buildCashCard()),
              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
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

  Widget _buildWalletCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF075B30), Color(0xFF0A7B42)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF075B30).withOpacity(0.25),
            blurRadius: 16.r,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.r),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(Iconsax.wallet_3, color: Colors.white, size: 20.sp),
                    ),
                    SizedBox(width: 10.w),
                    Flexible(
                      child: Text(
                        'Go Jatra Wallet',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Obx(() {
                final isDefault = controller.selectedPaymentId.value == 'wallet';
                return isDefault
                    ? Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          'PRIMARY',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepForestGreen,
                          ),
                        ),
                      )
                    : const SizedBox.shrink();
              }),
            ],
          ),
          SizedBox(height: 18.h),
          Text(
            'Total Available Balance',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.85),
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Obx(() => Text(
                      '₹${controller.walletBalance.value.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 26.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    )),
              ),
              SizedBox(width: 8.w),
              ElevatedButton.icon(
                onPressed: () => controller.openTopUpWalletSheet(),
                icon: Icon(Iconsax.add, color: AppColors.deepForestGreen, size: 16.sp),
                label: const Text(
                  'Top-up',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForestGreen,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.deepForestGreen,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpiCard() {
    final upis = controller.upiMethods;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
      ),
      child: Column(
        children: [
          ...upis.map((item) => _buildPaymentRow(item)),
          Divider(
            height: 1,
            thickness: 0.8,
            indent: 52.w,
            color: AppColors.warmBeige.withOpacity(0.7),
          ),
          InkWell(
            onTap: () => controller.openAddUpiSheet(),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20.r)),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
              child: Row(
                children: [
                  Icon(Iconsax.add_circle, color: AppColors.deepForestGreen, size: 22.sp),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Text(
                      'Add New UPI ID / VPA',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: AppColors.softSlate, size: 20.sp),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardsContainer() {
    final cards = controller.cardMethods;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
      ),
      child: Column(
        children: [
          ...cards.map((item) => _buildPaymentRow(item)),
          Divider(
            height: 1,
            thickness: 0.8,
            indent: 52.w,
            color: AppColors.warmBeige.withOpacity(0.7),
          ),
          InkWell(
            onTap: () => controller.openAddCardSheet(),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20.r)),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
              child: Row(
                children: [
                  Icon(Iconsax.card_add, color: AppColors.deepForestGreen, size: 22.sp),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Text(
                      'Add Credit or Debit Card',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: AppColors.softSlate, size: 20.sp),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCashCard() {
    final cash = controller.cashMethod;
    if (cash == null) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
      ),
      child: _buildPaymentRow(cash),
    );
  }

  Widget _buildPaymentRow(PaymentMethodModel item) {
    final isSelected = controller.selectedPaymentId.value == item.id;

    return InkWell(
      onTap: () => controller.setDefaultPayment(item.id),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.deepForestGreen.withOpacity(0.12)
                    : AppColors.warmIvory,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                item.fallbackIcon,
                color: isSelected ? AppColors.deepForestGreen : AppColors.softSlate,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.nearBlack,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    item.subtitle,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12.sp,
                      color: AppColors.softSlate,
                    ),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: item.id,
              groupValue: controller.selectedPaymentId.value,
              activeColor: AppColors.deepForestGreen,
              onChanged: (val) {
                if (val != null) controller.setDefaultPayment(val);
              },
            ),
          ],
        ),
      ),
    );
  }
}
