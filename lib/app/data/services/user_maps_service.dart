import 'dart:convert';
import 'dart:math';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import '../functions/app_config.dart';

class PlacePrediction {
  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;

  const PlacePrediction({
    required this.placeId,
    required this.description,
    required this.mainText,
    required this.secondaryText,
  });

  factory PlacePrediction.fromJson(Map<String, dynamic> json) {
    return PlacePrediction(
      placeId: (json['place_id'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      mainText: (json['main_text'] ?? '').toString(),
      secondaryText: (json['secondary_text'] ?? '').toString(),
    );
  }
}

class PlaceDetailsResult {
  final bool success;
  final String message;
  final String placeId;
  final String name;
  final String formattedAddress;
  final double? lat;
  final double? lng;
  final bool inServiceZone;
  final String? zoneName;

  const PlaceDetailsResult({
    required this.success,
    required this.message,
    this.placeId = '',
    this.name = '',
    this.formattedAddress = '',
    this.lat,
    this.lng,
    this.inServiceZone = true,
    this.zoneName,
  });
}

class ZoneCheckResult {
  final bool success;
  final String message;
  final bool serviceAvailable;
  final bool pickupInZone;
  final bool? dropInZone;
  final String? pickupZoneName;
  final String? dropZoneName;

  const ZoneCheckResult({
    required this.success,
    required this.message,
    required this.serviceAvailable,
    this.pickupInZone = false,
    this.dropInZone,
    this.pickupZoneName,
    this.dropZoneName,
  });
}

class RouteDirectionsResult {
  final bool success;
  final String message;
  final double distanceKm;
  final int durationMinutes;
  final String distanceText;
  final String durationText;
  final List<LatLng> points;

  const RouteDirectionsResult({
    required this.success,
    required this.message,
    this.distanceKm = 0,
    this.durationMinutes = 0,
    this.distanceText = '',
    this.durationText = '',
    this.points = const [],
  });
}

class UserMapsService {
  UserMapsService._();
  static final UserMapsService instance = UserMapsService._();

  final _rng = Random();

  String createSessionToken() {
    final hex = List.generate(16, (_) => _rng.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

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

  Future<List<PlacePrediction>> autocompletePlaces(
    String input, {
    double? lat,
    double? lng,
    String? sessionToken,
  }) async {
    final trimmed = input.trim();
    if (trimmed.length < 3 || !hasAuthToken) return [];
    try {
      final params = <String, String>{
        'input': trimmed,
        if (lat != null) 'lat': lat.toString(),
        if (lng != null) 'lng': lng.toString(),
        if (sessionToken != null && sessionToken.isNotEmpty)
          'sessiontoken': sessionToken,
      };
      final uri = Uri.parse('$BASE_URL$MAPS_AUTOCOMPLETE_URL')
          .replace(queryParameters: params);
      final res = await http
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 12));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        final list = decoded['data']['predictions'];
        if (list is List) {
          return list
              .whereType<Map<String, dynamic>>()
              .map(PlacePrediction.fromJson)
              .where((p) => p.placeId.isNotEmpty)
              .toList();
        }
      }
    } catch (_) {}
    return [];
  }

  Future<PlaceDetailsResult> getPlaceDetails(
    String placeId, {
    String? sessionToken,
  }) async {
    if (placeId.isEmpty || !hasAuthToken) {
      return const PlaceDetailsResult(
        success: false,
        message: 'Authentication or placeId missing.',
      );
    }
    try {
      final params = <String, String>{
        'place_id': placeId,
        if (sessionToken != null && sessionToken.isNotEmpty)
          'sessiontoken': sessionToken,
      };
      final uri = Uri.parse('$BASE_URL$MAPS_PLACE_DETAILS_URL')
          .replace(queryParameters: params);
      final res = await http
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 12));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>;
        final z = d['zone'] as Map<String, dynamic>?;
        return PlaceDetailsResult(
          success: true,
          message: (decoded['message'] ?? 'Resolved').toString(),
          placeId: (d['place_id'] ?? placeId).toString(),
          name: (d['name'] ?? '').toString(),
          formattedAddress: (d['formatted_address'] ?? '').toString(),
          lat: double.tryParse('${d['lat']}'),
          lng: double.tryParse('${d['lng']}'),
          inServiceZone: d['in_service_zone'] == true,
          zoneName: z?['name']?.toString(),
        );
      }
      if (decoded is Map<String, dynamic>) {
        return PlaceDetailsResult(
          success: false,
          message: (decoded['message'] ?? 'Unable to resolve place.').toString(),
        );
      }
    } catch (_) {}
    return const PlaceDetailsResult(
      success: false,
      message: 'Network error while resolving place.',
    );
  }

  Future<PlaceDetailsResult> reverseGeocode(double lat, double lng) async {
    if (!hasAuthToken) {
      return const PlaceDetailsResult(
        success: false,
        message: 'Login required for Google Maps geocode.',
      );
    }
    try {
      final uri = Uri.parse('$BASE_URL$MAPS_GEOCODE_URL').replace(
        queryParameters: {'lat': lat.toString(), 'lng': lng.toString()},
      );
      final res = await http
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 10));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>;
        final z = d['zone'] as Map<String, dynamic>?;
        return PlaceDetailsResult(
          success: true,
          message: (decoded['message'] ?? 'OK').toString(),
          placeId: (d['place_id'] ?? '').toString(),
          formattedAddress: (d['formatted_address'] ?? '').toString(),
          lat: double.tryParse('${d['lat']}') ?? lat,
          lng: double.tryParse('${d['lng']}') ?? lng,
          inServiceZone: d['in_service_zone'] == true,
          zoneName: z?['name']?.toString(),
        );
      }
    } catch (_) {}
    return const PlaceDetailsResult(
      success: false,
      message: 'Unable to reverse geocode coordinates.',
    );
  }

  Future<ZoneCheckResult> checkZone({
    required double pickupLat,
    required double pickupLng,
    double? dropLat,
    double? dropLng,
  }) async {
    if (!hasAuthToken) {
      return const ZoneCheckResult(
        success: false,
        message: 'Authentication required.',
        serviceAvailable: false,
      );
    }
    try {
      final res = await http
          .post(
            Uri.parse('$BASE_URL$MAPS_CHECK_ZONE_URL'),
            headers: _headers(),
            body: jsonEncode({
              'pickup_lat': pickupLat,
              'pickup_lng': pickupLng,
              'drop_lat': ?dropLat,
              'drop_lng': ?dropLng,
            }),
          )
          .timeout(const Duration(seconds: 10));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>;
        return ZoneCheckResult(
          success: true,
          message: (decoded['message'] ?? '').toString(),
          serviceAvailable: d['service_available'] == true,
          pickupInZone: d['pickup_in_zone'] == true,
          dropInZone: d['drop_in_zone'] is bool ? d['drop_in_zone'] as bool : null,
          pickupZoneName: (d['pickup_zone'] as Map<String, dynamic>?)?['name']?.toString(),
          dropZoneName: (d['drop_zone'] as Map<String, dynamic>?)?['name']?.toString(),
        );
      }
    } catch (_) {}
    return const ZoneCheckResult(
      success: false,
      message: 'Unable to verify service zone.',
      serviceAvailable: false,
    );
  }

  Future<RouteDirectionsResult> getDirections({
    required double pickupLat,
    required double pickupLng,
    required double dropLat,
    required double dropLng,
  }) async {
    if (!hasAuthToken) {
      return const RouteDirectionsResult(
        success: false,
        message: 'Authentication required.',
      );
    }
    try {
      final res = await http
          .post(
            Uri.parse('$BASE_URL$MAPS_DIRECTIONS_URL'),
            headers: _headers(),
            body: jsonEncode({
              'pickup_lat': pickupLat,
              'pickup_lng': pickupLng,
              'drop_lat': dropLat,
              'drop_lng': dropLng,
            }),
          )
          .timeout(const Duration(seconds: 15));
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>;
        final rawPts = (d['points'] as List?) ?? [];
        final pts = rawPts
            .whereType<Map<String, dynamic>>()
            .map((p) => LatLng(
                  double.tryParse('${p['lat']}') ?? 0,
                  double.tryParse('${p['lng']}') ?? 0,
                ))
            .toList();
        return RouteDirectionsResult(
          success: true,
          message: (decoded['message'] ?? '').toString(),
          distanceKm: double.tryParse('${d['distance_km']}') ?? 0,
          durationMinutes: int.tryParse('${d['duration_minutes']}') ?? 0,
          distanceText: (d['distance_text'] ?? '').toString(),
          durationText: (d['duration_text'] ?? '').toString(),
          points: pts,
        );
      }
      if (decoded is Map<String, dynamic>) {
        return RouteDirectionsResult(
          success: false,
          message: (decoded['message'] ?? 'Unable to calculate route.').toString(),
        );
      }
    } catch (_) {}
    return const RouteDirectionsResult(
      success: false,
      message: 'Network error while fetching route.',
    );
  }
}
