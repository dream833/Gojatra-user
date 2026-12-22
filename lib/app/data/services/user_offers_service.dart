import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../functions/app_config.dart';
import '../../modules/home/models/promo_offer_model.dart';

class OfferApplyResult {
  final bool success;
  final String message;
  final String? code;
  final double originalAmount;
  final double discountAmount;
  final double finalAmount;

  const OfferApplyResult({
    required this.success,
    required this.message,
    this.code,
    this.originalAmount = 0,
    this.discountAmount = 0,
    this.finalAmount = 0,
  });
}

class UserOffersService {
  UserOffersService._();
  static final UserOffersService instance = UserOffersService._();

  Map<String, String> _headers() {
    final token = getBox.read(USER_TOKEN)?.toString();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<PromoOfferModel>?> fetchOffersResult({
    double? amount,
    String? vehicleType,
  }) async {
    try {
      final params = <String, String>{
        if (amount != null) 'amount': amount.toString(),
        if (vehicleType != null && vehicleType.isNotEmpty)
          'vehicle_type': vehicleType,
      };
      final uri = Uri.parse('$BASE_URL$USER_OFFERS_LIST_URL')
          .replace(queryParameters: params.isEmpty ? null : params);
      final res = await http
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        debugPrint('UserOffersService.fetchOffersResult HTTP ${res.statusCode}: ${res.body}');
      }
      final bodyText = res.body.trimLeft();
      if (!bodyText.startsWith('{')) {
        // Fallback: retry without auth header if server threw a token-related error
        final publicRes = await http
            .get(uri, headers: const {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 12));
        final pubBody = publicRes.body.trimLeft();
        if (pubBody.startsWith('{')) {
          final pubDecoded = jsonDecode(pubBody);
          if (pubDecoded is Map<String, dynamic> &&
              pubDecoded['success'] == true &&
              pubDecoded['data'] is Map<String, dynamic>) {
            final rawList = pubDecoded['data']['offers'];
            if (rawList is List) {
              return rawList
                  .whereType<Map>()
                  .map((item) => PromoOfferModel.fromJson(Map<String, dynamic>.from(item)))
                  .where((o) => o.code.isNotEmpty)
                  .toList();
            }
          }
        }
        return null;
      }
      final decoded = jsonDecode(bodyText);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        final rawList = decoded['data']['offers'];
        if (rawList is List) {
          final parsed = <PromoOfferModel>[];
          for (final item in rawList) {
            if (item is Map) {
              final model = PromoOfferModel.fromJson(Map<String, dynamic>.from(item));
              if (model.code.isNotEmpty) parsed.add(model);
            }
          }
          return parsed;
        }
      }
    } catch (e) {
      debugPrint('UserOffersService.fetchOffersResult error: $e');
    }
    return null;
  }

  Future<List<PromoOfferModel>> fetchOffers({
    double? amount,
    String? vehicleType,
  }) async {
    return (await fetchOffersResult(
          amount: amount,
          vehicleType: vehicleType,
        )) ??
        [];
  }

  Future<OfferApplyResult> applyOffer({
    required String code,
    required double amount,
    String? vehicleType,
    String? referenceId,
    bool previewOnly = false,
  }) async {
    try {
      final uri = Uri.parse('$BASE_URL$USER_OFFERS_APPLY_URL');
      final res = await http
          .post(
            uri,
            headers: _headers(),
            body: jsonEncode({
              'code': code.trim().toUpperCase(),
              'amount': amount,
              if (vehicleType != null && vehicleType.isNotEmpty)
                'vehicle_type': vehicleType,
              if (referenceId != null && referenceId.isNotEmpty)
                'reference_id': referenceId,
              'preview_only': previewOnly,
            }),
          )
          .timeout(const Duration(seconds: 15));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        final data = decoded['data'] as Map<String, dynamic>?;
        return OfferApplyResult(
          success: decoded['success'] == true,
          message: (decoded['message'] ?? 'Unable to apply offer.').toString(),
          code: data?['code']?.toString(),
          originalAmount:
              double.tryParse('${data?['original_amount'] ?? amount}') ?? amount,
          discountAmount:
              double.tryParse('${data?['discount_amount'] ?? 0}') ?? 0,
          finalAmount:
              double.tryParse('${data?['final_amount'] ?? amount}') ?? amount,
        );
      }
    } catch (_) {}
    return OfferApplyResult(
      success: false,
      message: 'Network error while applying promo code.',
      originalAmount: amount,
      finalAmount: amount,
    );
  }
}
