import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gojtrauser/app/data/function/dio_function/app_config.dart';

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
  final amountController = TextEditingController(text: '200');
  final presetAmounts = const [100, 200, 500, 1000];

  final transactions = <WalletTransaction>[].obs;

  void selectPreset(int amount) {
    amountController.text = amount.toString();
  }

  void topUpWallet() {
    final amount = double.tryParse(amountController.text.trim()) ?? 0;
    if (amount <= 0) {
      AppConfig.showError(
        title: 'Invalid Amount',
        message: 'Please enter a valid amount to add.',
      );
      return;
    }

    walletBalance.value += amount;
    transactions.insert(
      0,
      WalletTransaction(
        title: 'Wallet Top-up',
        subtitle: 'Added to Go Jatra Wallet',
        amount: amount,
        isCredit: true,
      ),
    );
    AppConfig.showSuccess(
      title: 'Wallet Updated',
      message: '₹${amount.toStringAsFixed(0)} added to your wallet.',
    );
  }

  @override
  void onClose() {
    amountController.dispose();
    super.onClose();
  }
}
