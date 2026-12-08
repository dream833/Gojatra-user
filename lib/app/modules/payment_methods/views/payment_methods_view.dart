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
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWalletCard(),
              SizedBox(height: 16.h),
              _buildSectionHeader('UPI Payment'),
              SizedBox(height: 8.h),
              Obx(() => _buildUpiCard()),
              SizedBox(height: 16.h),
              _buildSectionHeader('Credit & Debit Cards'),
              SizedBox(height: 8.h),
              Obx(() => _buildCardsContainer()),
              SizedBox(height: 16.h),
              _buildSectionHeader('Pay on Delivery'),
              SizedBox(height: 8.h),
              Obx(() => _buildCashCard()),
              SizedBox(height: 24.h),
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
        fontSize: 12.sp,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.4,
        color: AppColors.softSlate,
      ),
    );
  }

  Widget _buildWalletCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(15.r),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(Iconsax.wallet_3, color: Colors.white, size: 18.sp),
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        'Go Jatra Wallet',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 14.5.sp,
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
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          'PRIMARY',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepForestGreen,
                          ),
                        ),
                      )
                    : const SizedBox.shrink();
              }),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'Total Available Balance',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.85),
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Obx(() => Text(
                      '₹${controller.walletBalance.value.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    )),
              ),
              SizedBox(width: 8.w),
              ElevatedButton.icon(
                onPressed: () => controller.openTopUpWalletSheet(),
                icon: Icon(Iconsax.add, color: AppColors.deepForestGreen, size: 15.sp),
                label: Text(
                  'Top-up',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepForestGreen,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.deepForestGreen,
                  elevation: 0,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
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
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
      ),
      child: Column(
        children: [
          ...upis.map((item) => _buildPaymentRow(item)),
          Divider(
            height: 1,
            thickness: 0.8,
            indent: 48.w,
            color: AppColors.warmBeige.withOpacity(0.7),
          ),
          InkWell(
            onTap: () => controller.openAddUpiSheet(),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(16.r)),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
              child: Row(
                children: [
                  Icon(Iconsax.add_circle, color: AppColors.deepForestGreen, size: 19.sp),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      'Add New UPI ID / VPA',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: AppColors.softSlate, size: 18.sp),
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
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
      ),
      child: Column(
        children: [
          ...cards.map((item) => _buildPaymentRow(item)),
          Divider(
            height: 1,
            thickness: 0.8,
            indent: 48.w,
            color: AppColors.warmBeige.withOpacity(0.7),
          ),
          InkWell(
            onTap: () => controller.openAddCardSheet(),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(16.r)),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
              child: Row(
                children: [
                  Icon(Iconsax.card_add, color: AppColors.deepForestGreen, size: 19.sp),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      'Add Credit or Debit Card',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: AppColors.softSlate, size: 18.sp),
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
        borderRadius: BorderRadius.circular(16.r),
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
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        child: Row(
          children: [
            Container(
              width: 34.r,
              height: 34.r,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.deepForestGreen.withOpacity(0.12)
                    : AppColors.warmIvory,
                borderRadius: BorderRadius.circular(9.r),
              ),
              child: Icon(
                item.fallbackIcon,
                color: isSelected ? AppColors.deepForestGreen : AppColors.softSlate,
                size: 18.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.nearBlack,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    item.subtitle,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 11.5.sp,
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
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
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
