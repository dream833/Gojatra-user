import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/payment_method_model.dart';
import '../views/widgets/add_card_sheet.dart';
import '../views/widgets/add_payment_sheets.dart';

class PaymentMethodsController extends GetxController {
  final RxDouble walletBalance = 450.00.obs;
  final RxString selectedPaymentId = 'wallet'.obs;

  final RxList<PaymentMethodModel> paymentMethods = <PaymentMethodModel>[
    const PaymentMethodModel(
      id: 'wallet',
      type: PaymentType.wallet,
      title: 'Go Jatra Wallet',
      subtitle: 'Fast 1-tap checkout with auto-refund',
      isDefault: true,
      balance: 450.00,
    ),
    const PaymentMethodModel(
      id: 'upi_gpay',
      type: PaymentType.upi,
      title: 'Google Pay',
      subtitle: 'sbs@okhdfcbank',
    ),
    const PaymentMethodModel(
      id: 'upi_phonepe',
      type: PaymentType.upi,
      title: 'PhonePe UPI',
      subtitle: '9876543210@ybl',
    ),
    const PaymentMethodModel(
      id: 'card_hdfc',
      type: PaymentType.card,
      title: 'HDFC Bank Credit Card',
      subtitle: 'Visa •••• 4829 (Exp: 08/28)',
    ),
    const PaymentMethodModel(
      id: 'card_icici',
      type: PaymentType.card,
      title: 'ICICI Bank Debit Card',
      subtitle: 'Mastercard •••• 1092 (Exp: 11/27)',
    ),
    const PaymentMethodModel(
      id: 'cash',
      type: PaymentType.cash,
      title: 'Cash on Ride',
      subtitle: 'Pay directly to driver after arrival',
    ),
  ].obs;

  List<PaymentMethodModel> get upiMethods =>
      paymentMethods.where((m) => m.type == PaymentType.upi).toList();

  List<PaymentMethodModel> get cardMethods =>
      paymentMethods.where((m) => m.type == PaymentType.card).toList();

  PaymentMethodModel? get cashMethod =>
      paymentMethods.firstWhereOrNull((m) => m.type == PaymentType.cash);

  PaymentMethodModel? get walletMethod =>
      paymentMethods.firstWhereOrNull((m) => m.type == PaymentType.wallet);

  void setDefaultPayment(String id) {
    selectedPaymentId.value = id;
    for (int i = 0; i < paymentMethods.length; i++) {
      paymentMethods[i] = paymentMethods[i].copyWith(
        isDefault: paymentMethods[i].id == id,
      );
    }
    final chosen = paymentMethods.firstWhereOrNull((m) => m.id == id);
    if (chosen != null) {
      Get.snackbar(
        'Default Payment Updated',
        '${chosen.title} set as primary payment for rides.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF075B30),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
        duration: const Duration(seconds: 2),
      );
    }
  }

  void topUpWallet(double amount) {
    if (amount <= 0) return;
    walletBalance.value += amount;
    final idx = paymentMethods.indexWhere((m) => m.id == 'wallet');
    if (idx != -1) {
      paymentMethods[idx] = paymentMethods[idx].copyWith(
        balance: walletBalance.value,
      );
    }
    Get.snackbar(
      'Wallet Loaded',
      '₹${amount.toStringAsFixed(0)} successfully added to your Go Jatra Wallet.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF075B30),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void addUpi(String upiId, String providerName) {
    final newId = 'upi_${DateTime.now().millisecondsSinceEpoch}';
    final newUpi = PaymentMethodModel(
      id: newId,
      type: PaymentType.upi,
      title: providerName,
      subtitle: upiId,
    );
    paymentMethods.add(newUpi);
    setDefaultPayment(newId);
  }

  void addCard({
    required String cardNumber,
    required String bankName,
    required String expiry,
  }) {
    final cleanDigits = cardNumber.replaceAll(' ', '');
    final lastFour = cleanDigits.length >= 4
        ? cleanDigits.substring(cleanDigits.length - 4)
        : '0000';
    final newId = 'card_${DateTime.now().millisecondsSinceEpoch}';
    final newCard = PaymentMethodModel(
      id: newId,
      type: PaymentType.card,
      title: bankName.isEmpty ? 'Credit / Debit Card' : bankName,
      subtitle: '•••• $lastFour (Exp: $expiry)',
    );
    paymentMethods.add(newCard);
    setDefaultPayment(newId);
  }

  void removeMethod(String id) {
    if (id == 'wallet' || id == 'cash') {
      Get.snackbar(
        'Action Not Allowed',
        'Default system payment methods cannot be deleted.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }
    paymentMethods.removeWhere((m) => m.id == id);
    if (selectedPaymentId.value == id) {
      setDefaultPayment('wallet');
    }
    Get.snackbar(
      'Payment Removed',
      'Payment option successfully deleted.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF171A18),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
    );
  }

  void openTopUpWalletSheet() {
    Get.bottomSheet(
      const TopUpWalletSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void openAddUpiSheet() {
    Get.bottomSheet(
      const AddUpiSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void openAddCardSheet() {
    Get.bottomSheet(
      const AddCardSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}
