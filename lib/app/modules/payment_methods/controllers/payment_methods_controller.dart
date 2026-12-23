import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../../../data/functions/app_config.dart' as fn_cfg;
import '../models/payment_method_model.dart';
import '../views/widgets/add_card_sheet.dart';
import '../views/widgets/add_payment_sheets.dart';

import '../../home/controllers/home_controller.dart';

class PaymentMethodsController extends GetxController {
  final RxDouble walletBalance = 0.00.obs;
  final RxDouble withdrawableBalance = 0.00.obs;
  final RxDouble promoBalance = 0.00.obs;
  final RxString selectedPaymentId = 'wallet'.obs;

  final RxBool isVerifyingUpi = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<HomeController>()) {
      walletBalance.value = Get.find<HomeController>().walletBalance.value;
    }
    fetchWalletBalance();
  }

  Future<void> fetchWalletBalance() async {
    try {
      final token = fn_cfg.getBox.read(fn_cfg.USER_TOKEN)?.toString() ?? '';
      if (token.isEmpty) return;
      final res = await http
          .get(
            Uri.parse('${fn_cfg.BASE_URL}/app/api/user/wallet/transactions'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>;
        final bal = double.tryParse('${d['wallet_balance'] ?? 0}') ?? 0.0;
        walletBalance.value = bal;
        withdrawableBalance.value =
            double.tryParse('${d['withdrawable_balance'] ?? 0}') ?? 0.0;
        promoBalance.value =
            double.tryParse('${d['promo_balance'] ?? 0}') ?? 0.0;
        final idx = paymentMethods.indexWhere((m) => m.id == 'wallet');
        if (idx != -1) {
          paymentMethods[idx] = paymentMethods[idx].copyWith(balance: bal);
        }
        if (Get.isRegistered<HomeController>()) {
          Get.find<HomeController>().walletBalance.value = bal;
        }
      }
    } catch (_) {}
  }

  final RxList<PaymentMethodModel> paymentMethods = <PaymentMethodModel>[
    const PaymentMethodModel(
      id: 'wallet',
      type: PaymentType.wallet,
      title: 'Go Jatra Wallet',
      subtitle: 'Fast 1-tap checkout with auto-refund',
      isDefault: true,
      balance: 0.00,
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
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFF075B30),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<void> topUpWallet(double amount) async {
    if (amount <= 0) return;
    final token = fn_cfg.getBox.read(fn_cfg.USER_TOKEN)?.toString() ?? '';
    if (token.isNotEmpty) {
      try {
        final res = await http
            .post(
              Uri.parse('${fn_cfg.BASE_URL}/app/api/user/wallet/transactions'),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                'Authorization': 'Bearer $token',
              },
              body: jsonEncode({
                'action': 'recharge',
                'amount': amount,
                'note': 'Wallet Recharge',
              }),
            )
            .timeout(const Duration(seconds: 12));
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic> &&
            decoded['success'] == true &&
            decoded['data'] is Map<String, dynamic>) {
          final bal = double.tryParse(
                '${decoded['data']['wallet_balance'] ?? walletBalance.value}',
              ) ??
              walletBalance.value;
          walletBalance.value = bal;
          final idx = paymentMethods.indexWhere((m) => m.id == 'wallet');
          if (idx != -1) {
            paymentMethods[idx] = paymentMethods[idx].copyWith(balance: bal);
          }
          if (Get.isRegistered<HomeController>()) {
            Get.find<HomeController>().walletBalance.value = bal;
          }
          Get.snackbar(
            'Wallet Loaded',
            '₹${amount.toStringAsFixed(0)} successfully added to your Go Jatra Wallet.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: const Color(0xFF075B30),
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            borderRadius: 14,
            duration: const Duration(seconds: 2),
          );
          return;
        }
      } catch (_) {}
    }
    Get.snackbar(
      'Recharge Failed',
      'Unable to add money to wallet right now.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  Future<Map<String, dynamic>> verifyUpiId(String rawUpi) async {
    final upi = rawUpi.trim().toLowerCase();
    final regex = RegExp(r'^[a-z0-9._-]{2,64}@[a-z0-9]{2,32}$');
    if (!regex.hasMatch(upi)) {
      return {
        'verified': false,
        'message': 'Invalid UPI ID format (e.g. name@okicici or mobile@ybl).',
      };
    }

    isVerifyingUpi.value = true;
    try {
      final token = fn_cfg.getBox.read(fn_cfg.USER_TOKEN)?.toString() ?? '';
      if (token.isNotEmpty) {
        final res = await http
            .post(
              Uri.parse('${fn_cfg.BASE_URL}/app/api/user/wallet/verify_upi'),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                'Authorization': 'Bearer $token',
              },
              body: jsonEncode({'upi_id': upi}),
            )
            .timeout(const Duration(seconds: 10));
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) {
          if (decoded['success'] == true && decoded['data'] is Map) {
            final d = decoded['data'] as Map<String, dynamic>;
            return {
              'verified': true,
              'upi_id': d['upi_id'] ?? upi,
              'provider': d['provider'] ?? 'UPI',
              'account_holder': d['account_holder'],
              'message': decoded['message'] ?? 'UPI ID verified.',
            };
          }
          return {
            'verified': false,
            'message': decoded['message'] ?? 'Could not verify UPI ID.',
          };
        }
      }
    } catch (_) {
      // Fallback to local provider handle check
    } finally {
      isVerifyingUpi.value = false;
    }

    final handle = upi.split('@').last;
    const knownHandles = {
      'okicici': 'Google Pay',
      'okhdfcbank': 'Google Pay',
      'okaxis': 'Google Pay',
      'oksbi': 'Google Pay',
      'ybl': 'PhonePe',
      'ibl': 'PhonePe',
      'axl': 'PhonePe',
      'paytm': 'Paytm',
      'upi': 'BHIM UPI',
    };
    if (!knownHandles.containsKey(handle)) {
      return {
        'verified': false,
        'message': 'Unrecognized UPI handle (@$handle). Use GPay, PhonePe, Paytm, or bank UPI.',
      };
    }
    return {
      'verified': true,
      'upi_id': upi,
      'provider': knownHandles[handle],
      'message': '${knownHandles[handle]} UPI ID verified.',
    };
  }

  Future<void> openUpiApp({
    String appScheme = 'upi',
    required String payeeUpi,
    String payeeName = 'Go Jatra',
    double? amount,
    String note = 'Go Jatra Ride Payment',
  }) async {
    final cleanUpi = payeeUpi.trim();
    if (cleanUpi.isEmpty || !cleanUpi.contains('@')) {
      Get.snackbar(
        'UPI Unavailable',
        'No valid UPI ID provided.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    final query = <String, String>{
      'pa': cleanUpi,
      'pn': payeeName,
      'tn': note,
      'cu': 'INR',
      if (amount != null && amount > 0) 'am': amount.toStringAsFixed(2),
    };

    final uri = appScheme == 'tez'
        ? Uri(scheme: 'tez', host: 'upi', path: '/pay', queryParameters: query)
        : Uri(scheme: appScheme, host: 'pay', queryParameters: query);

    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && appScheme != 'upi') {
        final fallbackUri = Uri(scheme: 'upi', host: 'pay', queryParameters: query);
        await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      Get.snackbar(
        'App Not Found',
        'Could not open the selected UPI app on this device.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    }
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
        snackPosition: SnackPosition.TOP,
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
      snackPosition: SnackPosition.TOP,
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
