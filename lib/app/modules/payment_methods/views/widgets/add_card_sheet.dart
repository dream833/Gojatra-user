import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:gojtrauser/app/data/config/appcolor.dart';
import '../../controllers/payment_methods_controller.dart';

class AddCardSheet extends GetView<PaymentMethodsController> {
  const AddCardSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final numberCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();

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
                  'Add Credit / Debit Card',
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
              controller: numberCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(fontFamily: 'Manrope', fontSize: 15.sp, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                labelText: 'Card Number',
                hintText: '4532 •••• •••• 8920',
                prefixIcon: const Icon(Iconsax.card, color: AppColors.deepForestGreen),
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
              controller: nameCtrl,
              style: TextStyle(fontFamily: 'Manrope', fontSize: 15.sp, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                labelText: 'Name on Card / Bank Name',
                hintText: 'HDFC Bank Visa',
                prefixIcon: const Icon(Iconsax.user, color: AppColors.deepForestGreen),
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
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: expiryCtrl,
                    style: TextStyle(fontFamily: 'Manrope', fontSize: 15.sp, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      labelText: 'Expiry (MM/YY)',
                      hintText: '12/28',
                      filled: true,
                      fillColor: AppColors.warmIvory,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: const BorderSide(color: AppColors.deepForestGreen, width: 1.6),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: TextField(
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    style: TextStyle(fontFamily: 'Manrope', fontSize: 15.sp, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      labelText: 'CVV',
                      hintText: '•••',
                      filled: true,
                      fillColor: AppColors.warmIvory,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: const BorderSide(color: AppColors.deepForestGreen, width: 1.6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () {
                final num = numberCtrl.text.trim();
                final exp = expiryCtrl.text.trim();
                if (num.isEmpty || exp.isEmpty) {
                  Get.snackbar(
                    'Incomplete Card Details',
                    'Please provide valid card number and expiry date.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red.shade700,
                    colorText: Colors.white,
                    margin: const EdgeInsets.all(16),
                  );
                  return;
                }
                controller.addCard(
                  cardNumber: num,
                  bankName: nameCtrl.text.trim().isEmpty ? 'Debit Card' : nameCtrl.text.trim(),
                  expiry: exp,
                );
                Get.back();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepForestGreen,
                minimumSize: Size(double.infinity, 50.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                elevation: 0,
              ),
              child: const Text(
                'Save Card',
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
