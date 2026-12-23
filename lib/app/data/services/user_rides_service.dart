import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';

import '../../modules/home/models/ride_service_model.dart';
import '../config/appcolor.dart';
import '../functions/app_config.dart';

class RideEstimateResponse {
  final bool success;
  final String message;
  final String tripScope;
  final double distanceKm;
  final int durationMinutes;
  final double pendingDue;
  final List<RideServiceModel> vehicles;

  const RideEstimateResponse({
    required this.success,
    required this.message,
    this.tripScope = 'local',
    this.distanceKm = 0,
    this.durationMinutes = 0,
    this.pendingDue = 0,
    this.vehicles = const [],
  });
}

class RideBookingResponse {
  final bool success;
  final String message;
  final int? rideId;
  final String? rideCode;
  final String? startOtp;
  final String? status;
  final double? estimatedFare;
  final double? pendingDue;
  final bool requiresDuePayment;

  const RideBookingResponse({
    required this.success,
    required this.message,
    this.rideId,
    this.rideCode,
    this.startOtp,
    this.status,
    this.estimatedFare,
    this.pendingDue,
    this.requiresDuePayment = false,
  });
}

class RideCancelResponse {
  final bool success;
  final String message;
  final double cancellationCharge;
  final double pendingDue;

  const RideCancelResponse({
    required this.success,
    required this.message,
    this.cancellationCharge = 0,
    this.pendingDue = 0,
  });
}

class UserRidesService {
  UserRidesService._();
  static final UserRidesService instance = UserRidesService._();

  Map<String, String> _headers() {
    final token = getBox.read(USER_TOKEN)?.toString();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  bool get hasAuthToken {
    final token = getBox.read(USER_TOKEN)?.toString();
    return token != null && token.isNotEmpty;
  }

  Future<RideEstimateResponse> estimateRides({
    required double pickupLat,
    required double pickupLng,
    required double dropLat,
    required double dropLng,
    String? promoCode,
  }) async {
    if (!hasAuthToken) {
      return const RideEstimateResponse(
        success: false,
        message: 'Authentication required.',
      );
    }
    try {
      final res = await http
          .post(
            Uri.parse('$BASE_URL$RIDES_ESTIMATE_URL'),
            headers: _headers(),
            body: jsonEncode({
              'pickup_lat': pickupLat,
              'pickup_lng': pickupLng,
              'drop_lat': dropLat,
              'drop_lng': dropLng,
              if (promoCode != null && promoCode.isNotEmpty)
                'promo_code': promoCode,
            }),
          )
          .timeout(const Duration(seconds: 15));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>;
        final route = d['route'] as Map<String, dynamic>? ?? {};
        final rawVehicles = (d['vehicles'] as List?) ?? [];
        final vehicles = rawVehicles.whereType<Map<String, dynamic>>().map((v) {
          final slug = (v['vehicle_type'] ?? '').toString();
          final isBike = slug == 'bike';
          final isAuto = slug == 'auto';
          final color = isBike
              ? AppColors.primary
              : isAuto
                  ? AppColors.accentOrange
                  : const Color(0xFF2563EB);
          return RideServiceModel(
            id: slug,
            name: (v['vehicle_name'] ?? slug).toString(),
            description: (v['description'] ?? '').toString(),
            icon: isBike ? Iconsax.routing : Iconsax.car,
            eta: (v['eta_is_realtime'] == true && v['eta_minutes'] != null)
                ? '${v['eta_minutes']} min'
                : '',
            price: double.tryParse('${v['final_fare'] ?? v['estimated_fare'] ?? 0}') ?? 0,
            capacity: int.tryParse('${v['capacity'] ?? 4}') ?? 4,
            tripDurationMinutes:
                int.tryParse('${v['trip_duration_minutes'] ?? 0}') ?? 0,
            themeColor: color,
            badgeColor: color,
            badgeText: (v['time_slot_label'] ?? '').toString(),
            iconImage: v['icon_image']?.toString(),
          );
        }).toList();

        return RideEstimateResponse(
          success: true,
          message: (decoded['message'] ?? 'OK').toString(),
          tripScope: (d['trip_scope'] ?? 'local').toString(),
          distanceKm: double.tryParse('${route['distance_km'] ?? 0}') ?? 0,
          durationMinutes:
              int.tryParse('${route['duration_minutes'] ?? 0}') ?? 0,
          pendingDue: double.tryParse('${d['pending_due'] ?? 0}') ?? 0,
          vehicles: vehicles,
        );
      }
      if (decoded is Map<String, dynamic>) {
        return RideEstimateResponse(
          success: false,
          message: (decoded['message'] ?? 'Unable to estimate fare.').toString(),
        );
      }
    } catch (_) {}
    return const RideEstimateResponse(
      success: false,
      message: 'Network error while estimating ride fare.',
    );
  }

  Future<RideBookingResponse> createRide({
    required String vehicleType,
    required String pickupAddress,
    required double pickupLat,
    required double pickupLng,
    required String dropAddress,
    required double dropLat,
    required double dropLng,
    String paymentMode = 'cash',
    String? promoCode,
  }) async {
    if (!hasAuthToken) {
      return const RideBookingResponse(
        success: false,
        message: 'Authentication required.',
      );
    }
    try {
      final res = await http
          .post(
            Uri.parse('$BASE_URL$RIDES_CREATE_URL'),
            headers: _headers(),
            body: jsonEncode({
              'vehicle_type': vehicleType,
              'pickup_address': pickupAddress,
              'pickup_lat': pickupLat,
              'pickup_lng': pickupLng,
              'drop_address': dropAddress,
              'drop_lat': dropLat,
              'drop_lng': dropLng,
              'payment_mode': paymentMode,
              if (promoCode != null && promoCode.isNotEmpty)
                'promo_code': promoCode,
            }),
          )
          .timeout(const Duration(seconds: 15));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>?;
        return RideBookingResponse(
          success: decoded['success'] == true,
          message: (decoded['message'] ?? '').toString(),
          rideId: int.tryParse('${d?['ride_id']}'),
          rideCode: d?['ride_code']?.toString(),
          startOtp: d?['start_otp']?.toString(),
          status: d?['status']?.toString(),
          estimatedFare: double.tryParse('${d?['estimated_fare']}'),
          pendingDue: double.tryParse('${d?['pending_due'] ?? ''}'),
          requiresDuePayment: d?['requires_due_payment'] == true,
        );
      }
    } catch (_) {}
    return const RideBookingResponse(
      success: false,
      message: 'Network error while booking ride.',
    );
  }

  Future<Map<String, List<Map<String, dynamic>>>?> fetchMyRides() async {
    if (!hasAuthToken) return null;
    try {
      final res = await http
          .get(Uri.parse('$BASE_URL$RIDES_LIST_URL'), headers: _headers())
          .timeout(const Duration(seconds: 12));
      if (!res.body.trimLeft().startsWith('{')) return null;
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>;
        final active = (d['active_rides'] as List? ?? [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        final completed = (d['completed_rides'] as List? ?? [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        return {'active': active, 'completed': completed};
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> getRideStatus(int rideId) async {
    if (!hasAuthToken) return null;
    try {
      final uri = Uri.parse('$BASE_URL$RIDES_STATUS_URL')
          .replace(queryParameters: {'ride_id': '$rideId'});
      final res = await http
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 10));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        return decoded['data'] as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<RideCancelResponse> cancelRideDetailed(int rideId, String reason) async {
    if (!hasAuthToken) {
      return const RideCancelResponse(success: false, message: 'Authentication required.');
    }
    try {
      final res = await http
          .post(
            Uri.parse('$BASE_URL$RIDES_CANCEL_URL'),
            headers: _headers(),
            body: jsonEncode({'ride_id': rideId, 'reason': reason}),
          )
          .timeout(const Duration(seconds: 10));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>?;
        return RideCancelResponse(
          success: decoded['success'] == true,
          message: (decoded['message'] ?? 'Ride cancelled.').toString(),
          cancellationCharge: double.tryParse('${d?['cancellation_charge'] ?? 0}') ?? 0,
          pendingDue: double.tryParse('${d?['pending_due'] ?? 0}') ?? 0,
        );
      }
    } catch (_) {}
    return const RideCancelResponse(success: false, message: 'Network error while cancelling ride.');
  }

  Future<bool> cancelRide(int rideId, String reason) async {
    final res = await cancelRideDetailed(rideId, reason);
    return res.success;
  }

  Future<RideCancelResponse> clearPendingDue({String paymentMode = 'upi'}) async {
    if (!hasAuthToken) {
      return const RideCancelResponse(success: false, message: 'Authentication required.');
    }
    try {
      final res = await http
          .post(
            Uri.parse('$BASE_URL$RIDES_CLEAR_DUE_URL'),
            headers: _headers(),
            body: jsonEncode({'payment_mode': paymentMode}),
          )
          .timeout(const Duration(seconds: 12));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>?;
        return RideCancelResponse(
          success: decoded['success'] == true,
          message: (decoded['message'] ?? '').toString(),
          pendingDue: double.tryParse('${d?['pending_due'] ?? 0}') ?? 0,
        );
      }
    } catch (_) {}
    return const RideCancelResponse(success: false, message: 'Network error while clearing pending due.');
  }

  Future<Map<String, dynamic>> submitRideRating({
    required int rideId,
    required int rating,
    String review = '',
    List<String> tags = const [],
  }) async {
    if (!hasAuthToken || rideId <= 0) {
      return {'success': false, 'message': 'Unable to submit rating right now.'};
    }
    try {
      final res = await http
          .post(
            Uri.parse('$BASE_URL/app/api/user/rides/rate'),
            headers: _headers(),
            body: jsonEncode({
              'ride_id': rideId,
              'rating': rating,
              'review': review.trim(),
              'tags': tags,
            }),
          )
          .timeout(const Duration(seconds: 12));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>?;
        return {
          'success': decoded['success'] == true,
          'message': (decoded['message'] ?? 'Rating saved.').toString(),
          'captain_rating': double.tryParse('${d?['captain_rating'] ?? ''}'),
        };
      }
    } catch (_) {}
    return {'success': false, 'message': 'Network error while submitting rating.'};
  }
}
