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
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Container(
            padding: EdgeInsets.all(6.r),
            decoration: BoxDecoration(
              color: AppColors.softWhite,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.warmBeige),
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.nearBlack,
              size: 16.sp,
            ),
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Go Jatra Wallet',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: AppColors.nearBlack,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: controller.fetchWalletData,
            icon: Icon(
              Iconsax.refresh,
              color: AppColors.deepForestGreen,
              size: 19.sp,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.deepForestGreen,
          onRefresh: controller.fetchWalletData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 28.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroWalletCard(),
                SizedBox(height: 20.h),
                _buildSectionHeader(
                  'Quick Top-Up',
                  subtitle: 'Instant UPI & zero fee',
                ),
                SizedBox(height: 10.h),
                _buildTopUpCard(),
                SizedBox(height: 22.h),
                Obx(() => _buildSectionHeader(
                      'Recent Activity',
                      subtitle: controller.transactions.isEmpty
                          ? null
                          : '${controller.transactions.length} entries',
                    )),
                SizedBox(height: 10.h),
                Obx(() => _buildTransactionsList()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {String? subtitle}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.1,
            color: AppColors.nearBlack,
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.softSlate,
            ),
          ),
      ],
    );
  }

  Widget _buildHeroWalletCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0A4A29), Color(0xFF075B30), Color(0xFF05331B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: AppColors.champagneGold.withOpacity(0.45),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF075B30).withOpacity(0.28),
            blurRadius: 22.r,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -28.w,
            top: -28.h,
            child: Container(
              width: 130.r,
              height: 130.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.champagneGold.withOpacity(0.08),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8.r),
                          decoration: BoxDecoration(
                            color: AppColors.champagneGold.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Iconsax.wallet_2,
                            color: AppColors.champagneGold,
                            size: 18.sp,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GOPAY WALLET',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                                color: AppColors.champagneGold,
                              ),
                            ),
                            Text(
                              'Total Available Balance',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(0.85),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 9.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.16),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.shield_tick,
                            size: 12.sp,
                            color: const Color(0xFF86EFAC),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'Verified',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                Obx(() => Text(
                      '₹${controller.walletBalance.value.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 32.sp,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                        color: Colors.white,
                      ),
                    )),
                SizedBox(height: 16.h),
                Obx(() => Row(
                      children: [
                        Expanded(
                          child: _buildBalanceBreakdownPill(
                            icon: Iconsax.money_recive,
                            label: 'Withdrawable',
                            value:
                                '₹${controller.withdrawableBalance.value.toStringAsFixed(0)}',
                            accent: const Color(0xFF86EFAC),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: _buildBalanceBreakdownPill(
                            icon: Iconsax.ticket_discount,
                            label: 'Promo (Ride Only)',
                            value:
                                '₹${controller.promoBalance.value.toStringAsFixed(0)}',
                            accent: AppColors.champagneGold,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Material(
                          color: AppColors.champagneGold,
                          borderRadius: BorderRadius.circular(14.r),
                          child: InkWell(
                            onTap: _openWithdrawSheet,
                            borderRadius: BorderRadius.circular(14.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 14.h,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Iconsax.export_1,
                                    size: 14.sp,
                                    color: AppColors.nearBlack,
                                  ),
                                  SizedBox(width: 5.w),
                                  Text(
                                    'Withdraw',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.nearBlack,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )),
                Obx(() {
                  final due = controller.pendingDue.value;
                  if (due <= 0) return const SizedBox.shrink();
                  return Container(
                    margin: EdgeInsets.only(top: 12.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 9.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFB3261E).withOpacity(0.92),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Iconsax.info_circle,
                          color: Colors.white,
                          size: 15.sp,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            'Pending Cancellation Due: ₹${due.toStringAsFixed(0)} (added to next confirmed ride)',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceBreakdownPill({
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.11),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 11.sp, color: accent),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.84),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _openWithdrawSheet() {
    if (controller.withdrawableBalance.value < 10) {
      Get.snackbar(
        'Nothing to Withdraw',
        controller.promoBalance.value > 0
            ? 'Coupon/promo money can only be used on rides. Only self-added money (₹10+) can be withdrawn.'
            : 'Add money to your wallet first to withdraw self-added funds.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.nearBlack,
        colorText: Colors.white,
        margin: EdgeInsets.all(16.r),
        borderRadius: 14,
      );
      return;
    }

    controller.withdrawAmountController.text =
        controller.withdrawableBalance.value.toStringAsFixed(0);
    Get.bottomSheet(
      SafeArea(
        top: false,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 22.h),
            decoration: BoxDecoration(
              color: AppColors.warmIvory,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
              border: Border.all(color: AppColors.warmBeige),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.warmBeige,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.r),
                      decoration: BoxDecoration(
                        color: AppColors.deepForestGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Iconsax.export_1,
                        size: 20.sp,
                        color: AppColors.deepForestGreen,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Withdraw Self-Added Money',
                            style: TextStyle(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.nearBlack,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Withdrawable: ₹${controller.withdrawableBalance.value.toStringAsFixed(2)} • Promo is ride-only',
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              color: AppColors.softSlate,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: controller.withdrawAmountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nearBlack,
                  ),
                  decoration: InputDecoration(
                    prefixText: '₹ ',
                    labelText: 'Withdrawal Amount',
                    filled: true,
                    fillColor: AppColors.softWhite,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: const BorderSide(color: AppColors.warmBeige),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: const BorderSide(color: AppColors.warmBeige),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: controller.withdrawUpiController,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.nearBlack,
                  ),
                  decoration: InputDecoration(
                    hintText: 'yourname@okaxis',
                    labelText: 'Destination UPI ID',
                    prefixIcon: Icon(
                      Iconsax.scan_barcode,
                      size: 18.sp,
                      color: AppColors.deepForestGreen,
                    ),
                    filled: true,
                    fillColor: AppColors.softWhite,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: const BorderSide(color: AppColors.warmBeige),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: const BorderSide(color: AppColors.warmBeige),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: ElevatedButton(
                      onPressed: controller.isWithdrawing.value
                          ? null
                          : () {
                              final amt = double.tryParse(
                                    controller.withdrawAmountController.text
                                        .trim(),
                                  ) ??
                                  0;
                              controller.withdrawSelfAdded(
                                amount: amt,
                                upiId: controller.withdrawUpiController.text,
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepForestGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      child: controller.isWithdrawing.value
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Withdraw to UPI',
                              style: TextStyle(
                                fontSize: 14.5.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildTopUpCard() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 14.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 54.h,
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            decoration: BoxDecoration(
              color: AppColors.warmIvory,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.warmBeige),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: AppColors.deepForestGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    '₹',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w900,
                      color: AppColors.deepForestGreen,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: TextField(
                    controller: controller.amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: TextStyle(
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w800,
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
          SizedBox(height: 12.h),
          Row(
            children: controller.presetAmounts.map((amt) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: amt == controller.presetAmounts.last ? 0 : 8.w,
                  ),
                  child: Material(
                    color: AppColors.warmIvory,
                    borderRadius: BorderRadius.circular(12.r),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        controller.selectPreset(amt);
                      },
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: AppColors.warmBeige),
                        ),
                        child: Text(
                          '+₹$amt',
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepForestGreen,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 14.h),
          Obx(
            () => SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton.icon(
                onPressed: controller.isRecharging.value
                    ? null
                    : controller.topUpWallet,
                icon: controller.isRecharging.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(Iconsax.add_circle, size: 19.sp),
                label: Text(
                  controller.isRecharging.value
                      ? 'Adding Money...'
                      : 'Add Money to Wallet',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForestGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsList() {
    if (controller.isLoading.value && controller.transactions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 32.h),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: AppColors.deepForestGreen),
        ),
      );
    }

    if (controller.transactions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 18.w),
        decoration: BoxDecoration(
          color: AppColors.softWhite,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: AppColors.warmIvory,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.warmBeige),
              ),
              child: Icon(
                Iconsax.receipt_item,
                size: 26.sp,
                color: AppColors.deepForestGreen,
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              'No wallet transactions yet',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.nearBlack,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Top-ups, ride payments, and promo credits will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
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
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.warmBeige.withOpacity(0.85)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 12.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(vertical: 6.h),
        itemCount: controller.transactions.length,
        separatorBuilder: (_, _) => Divider(
          height: 1,
          indent: 62.w,
          endIndent: 14.w,
          color: AppColors.warmBeige.withOpacity(0.7),
        ),
        itemBuilder: (_, index) {
          final tx = controller.transactions[index];
          final creditColor = AppColors.deepForestGreen;
          const debitColor = Color(0xFFB3261E);
          final accent = tx.isCredit ? creditColor : debitColor;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
            child: Row(
              children: [
                Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.11),
                    borderRadius: BorderRadius.circular(11.r),
                  ),
                  child: Icon(
                    tx.isCredit ? Iconsax.arrow_down_2 : Iconsax.arrow_up_3,
                    color: accent,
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.nearBlack,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        tx.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.softSlate,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 9.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.09),
                    borderRadius: BorderRadius.circular(9.r),
                  ),
                  child: Text(
                    '${tx.isCredit ? '+' : '-'}₹${tx.amount.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
