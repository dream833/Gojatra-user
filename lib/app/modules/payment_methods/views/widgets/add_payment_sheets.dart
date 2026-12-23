import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/payment_methods_controller.dart';

class TopUpWalletSheet extends GetView<PaymentMethodsController> {
  const TopUpWalletSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final amountCtrl = TextEditingController(text: '200');
    final RxDouble quickAmount = 200.0.obs;

    return Container(
      padding: EdgeInsets.only(
        top: 20.h,
        left: 20.w,
        right: 20.w,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 24.r,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44.w,
                height: 4.5.h,
                decoration: BoxDecoration(
                  color: AppColors.warmBeige,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
            SizedBox(height: 18.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Top-up Wallet',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.nearBlack,
                  ),
                ),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: BoxDecoration(
                      color: AppColors.warmBeige.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, size: 18.sp, color: AppColors.nearBlack),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            Text(
              'Enter Amount',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.softSlate,
              ),
            ),
            SizedBox(height: 10.h),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 24.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.deepForestGreen,
              ),
              decoration: InputDecoration(
                prefixText: '₹ ',
                prefixStyle: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepForestGreen,
                ),
                filled: true,
                fillColor: AppColors.warmIvory,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: BorderSide(color: AppColors.warmBeige.withOpacity(0.8)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: const BorderSide(color: AppColors.deepForestGreen, width: 1.6),
                ),
              ),
              onChanged: (val) {
                final d = double.tryParse(val);
                if (d != null) quickAmount.value = d;
              },
            ),
            SizedBox(height: 14.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [100.0, 200.0, 500.0, 1000.0].map((amt) {
                return Obx(() {
                  final isSel = quickAmount.value == amt;
                  return GestureDetector(
                    onTap: () {
                      quickAmount.value = amt;
                      amountCtrl.text = amt.toInt().toString();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        color: isSel ? AppColors.deepForestGreen : AppColors.warmIvory,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isSel ? AppColors.deepForestGreen : AppColors.warmBeige,
                        ),
                      ),
                      child: Text(
                        '+₹${amt.toInt()}',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: isSel ? Colors.white : AppColors.nearBlack,
                        ),
                      ),
                    ),
                  );
                });
              }).toList(),
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () {
                final val = double.tryParse(amountCtrl.text.trim()) ?? 0;
                if (val <= 0) {
                  Get.snackbar(
                    'Invalid Amount',
                    'Please enter a valid amount greater than ₹0.',
                    snackPosition: SnackPosition.TOP,
                  );
                  return;
                }
                controller.topUpWallet(val);
                Get.back();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForestGreen,
                minimumSize: Size(double.infinity, 50.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                elevation: 0,
              ),
              child: const Text(
                'Proceed to Pay',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 15,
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

class AddUpiSheet extends GetView<PaymentMethodsController> {
  const AddUpiSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final upiCtrl = TextEditingController();
    final providerCtrl = TextEditingController(text: 'Google Pay / BHIM');

    return Container(
      padding: EdgeInsets.only(
        top: 20.h,
        left: 20.w,
        right: 20.w,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44.w,
                height: 4.5.h,
                decoration: BoxDecoration(
                  color: AppColors.warmBeige,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
            SizedBox(height: 18.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add New UPI ID',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.nearBlack,
                  ),
                ),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: BoxDecoration(
                      color: AppColors.warmBeige.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, size: 18.sp, color: AppColors.nearBlack),
                  ),
                ),
              ],
            ),
            SizedBox(height: 18.h),
            TextField(
              controller: upiCtrl,
              autofocus: true,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.nearBlack,
              ),
              decoration: InputDecoration(
                labelText: 'UPI ID / VPA',
                hintText: 'username@bank or 9876543210@upi',
                prefixIcon: const Icon(Iconsax.scan_barcode, color: AppColors.deepForestGreen),
                filled: true,
                fillColor: AppColors.warmIvory,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: const BorderSide(color: AppColors.deepForestGreen, width: 1.6),
                ),
              ),
            ),
            SizedBox(height: 14.h),
            TextField(
              controller: providerCtrl,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.nearBlack,
              ),
              decoration: InputDecoration(
                labelText: 'Label Name (Optional)',
                prefixIcon: const Icon(Iconsax.tag, color: AppColors.deepForestGreen),
                filled: true,
                fillColor: AppColors.warmIvory,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: const BorderSide(color: AppColors.deepForestGreen, width: 1.6),
                ),
              ),
            ),
            SizedBox(height: 24.h),
            Obx(() {
              final verifying = controller.isVerifyingUpi.value;
              return ElevatedButton(
                onPressed: verifying
                    ? null
                    : () async {
                        final upi = upiCtrl.text.trim();
                        final res = await controller.verifyUpiId(upi);
                        if (res['verified'] != true) {
                          Get.snackbar(
                            'Verification Failed',
                            (res['message'] ?? 'Invalid UPI ID.').toString(),
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: Colors.red.shade700,
                            colorText: Colors.white,
                            margin: const EdgeInsets.all(16),
                          );
                          return;
                        }
                        final detectedProvider =
                            (res['provider'] ?? 'UPI').toString();
                        final holder = res['account_holder']?.toString();
                        final label = providerCtrl.text.trim().isNotEmpty
                            ? providerCtrl.text.trim()
                            : (holder != null && holder.isNotEmpty
                                  ? '$detectedProvider ($holder)'
                                  : '$detectedProvider (Verified)');
                        controller.addUpi(
                          (res['upi_id'] ?? upi).toString(),
                          label,
                        );
                        Get.back();
                        Get.snackbar(
                          'UPI Verified & Added',
                          (res['message'] ?? '$detectedProvider UPI verified.')
                              .toString(),
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: AppColors.deepForestGreen,
                          colorText: Colors.white,
                          margin: const EdgeInsets.all(16),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepForestGreen,
                  minimumSize: Size(double.infinity, 50.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  elevation: 0,
                ),
                child: verifying
                    ? SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Verify & Save UPI',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
              );
            }),
          ],
        ),
      ),
    );
  }
}


