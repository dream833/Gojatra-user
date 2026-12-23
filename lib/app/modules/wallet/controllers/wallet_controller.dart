import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:gojtrauser/app/data/function/dio_function/app_config.dart';
import 'package:gojtrauser/app/data/functions/app_config.dart' as fn_cfg;
import '../../home/controllers/home_controller.dart';

class WalletTransaction {
  final String title;
  final String subtitle;
  final double amount;
  final bool isCredit;

  const WalletTransaction({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isCredit,
  });
}

class WalletController extends GetxController {
  final walletBalance = 0.0.obs;
  final withdrawableBalance = 0.0.obs;
  final promoBalance = 0.0.obs;
  final pendingDue = 0.0.obs;

  final isLoading = false.obs;
  final isRecharging = false.obs;
  final isWithdrawing = false.obs;

  final amountController = TextEditingController(text: '200');
  final withdrawAmountController = TextEditingController();
  final withdrawUpiController = TextEditingController();
  final presetAmounts = const [100, 200, 500, 1000];

  final transactions = <WalletTransaction>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchWalletData();
  }

  Map<String, String> _headers() {
    final token = fn_cfg.getBox.read(fn_cfg.USER_TOKEN)?.toString() ?? '';
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> fetchWalletData() async {
    final token = fn_cfg.getBox.read(fn_cfg.USER_TOKEN)?.toString() ?? '';
    if (token.isEmpty) return;

    isLoading.value = true;
    try {
      final res = await http
          .get(
            Uri.parse('${fn_cfg.BASE_URL}/app/api/user/wallet/transactions'),
            headers: _headers(),
          )
          .timeout(const Duration(seconds: 12));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        _applyWalletPayload(decoded['data'] as Map<String, dynamic>);
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  void _applyWalletPayload(Map<String, dynamic> data) {
    walletBalance.value =
        double.tryParse('${data['wallet_balance'] ?? 0}') ?? 0.0;
    withdrawableBalance.value =
        double.tryParse('${data['withdrawable_balance'] ?? 0}') ?? 0.0;
    promoBalance.value =
        double.tryParse('${data['promo_balance'] ?? 0}') ?? 0.0;
    pendingDue.value =
        double.tryParse('${data['pending_due'] ?? 0}') ?? 0.0;

    if (Get.isRegistered<HomeController>()) {
      final h = Get.find<HomeController>();
      h.walletBalance.value = walletBalance.value;
      h.pendingDue.value = pendingDue.value;
    }

    final rawList = (data['transactions'] as List?) ?? [];
    final mapped = rawList.whereType<Map<String, dynamic>>().map((t) {
      return WalletTransaction(
        title: (t['title'] ?? 'Wallet Transaction').toString(),
        subtitle: (t['subtitle'] ?? '').toString(),
        amount: double.tryParse('${t['amount'] ?? 0}') ?? 0.0,
        isCredit: t['is_credit'] == true || t['type'] == 'credit',
      );
    }).toList();
    transactions.assignAll(mapped);
  }

  void selectPreset(int amount) {
    amountController.text = amount.toString();
  }

  Future<void> topUpWallet() async {
    final amount = double.tryParse(amountController.text.trim()) ?? 0;
    if (amount <= 0) {
      AppConfig.showError(
        title: 'Invalid Amount',
        message: 'Please enter a valid amount to add.',
      );
      return;
    }

    final token = fn_cfg.getBox.read(fn_cfg.USER_TOKEN)?.toString() ?? '';
    if (token.isNotEmpty) {
      isRecharging.value = true;
      try {
        final res = await http
            .post(
              Uri.parse('${fn_cfg.BASE_URL}/app/api/user/wallet/transactions'),
              headers: _headers(),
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
          _applyWalletPayload(decoded['data'] as Map<String, dynamic>);
          AppConfig.showSuccess(
            title: 'Wallet Recharged',
            message: '+₹${amount.toStringAsFixed(0)} added to your wallet.',
          );
          return;
        }
        AppConfig.showError(
          title: 'Recharge Failed',
          message: decoded is Map
              ? (decoded['message'] ?? 'Could not add money').toString()
              : 'Could not add money',
        );
        return;
      } catch (_) {
        AppConfig.showError(
          title: 'Network Error',
          message: 'Could not reach server. Please try again.',
        );
      } finally {
        isRecharging.value = false;
      }
    }
  }

  Future<bool> withdrawSelfAdded({
    required double amount,
    required String upiId,
  }) async {
    if (amount < 10) {
      AppConfig.showError(
        title: 'Invalid Amount',
        message: 'Minimum withdrawal amount is ₹10.',
      );
      return false;
    }
    if (upiId.trim().isEmpty || !upiId.contains('@')) {
      AppConfig.showError(
        title: 'Invalid UPI ID',
        message: 'Please enter a valid UPI ID (e.g. name@okaxis).',
      );
      return false;
    }

    final token = fn_cfg.getBox.read(fn_cfg.USER_TOKEN)?.toString() ?? '';
    if (token.isEmpty) return false;

    isWithdrawing.value = true;
    try {
      final res = await http
          .post(
            Uri.parse('${fn_cfg.BASE_URL}/app/api/user/wallet/transactions'),
            headers: _headers(),
            body: jsonEncode({
              'action': 'withdraw',
              'amount': amount,
              'upi_id': upiId.trim(),
            }),
          )
          .timeout(const Duration(seconds: 12));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        _applyWalletPayload(decoded['data'] as Map<String, dynamic>);
        Get.back();
        AppConfig.showSuccess(
          title: 'Withdrawal Initiated',
          message: '₹${amount.toStringAsFixed(0)} withdrawn to $upiId.',
        );
        return true;
      }
      AppConfig.showError(
        title: 'Withdrawal Not Allowed',
        message: decoded is Map
            ? (decoded['message'] ?? 'Unable to process withdrawal').toString()
            : 'Unable to process withdrawal',
      );
    } catch (_) {
      AppConfig.showError(
        title: 'Network Error',
        message: 'Could not reach server. Please try again.',
      );
    } finally {
      isWithdrawing.value = false;
    }
    return false;
  }

  @override
  void onClose() {
    amountController.dispose();
    withdrawAmountController.dispose();
    withdrawUpiController.dispose();
    super.onClose();
  }
}
