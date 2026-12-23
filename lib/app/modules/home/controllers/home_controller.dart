import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';

import 'package:gojtrauser/app/data/config/app_config.dart';
import 'package:gojtrauser/app/data/functions/app_config.dart' as fn_cfg;
import 'package:gojtrauser/app/data/services/location_service.dart';
import '../../../routes/app_pages.dart';
import '../../../widgets/app_shimmer.dart';
import '../../../widgets/sos_safety_sheet.dart';
import '../models/home_mock_data.dart';
import '../models/promo_offer_model.dart';
import '../../../data/services/user_ads_service.dart';
import '../../../data/services/user_offers_service.dart';
import '../models/recent_search_model.dart';
import '../models/ride_service_model.dart';
import '../models/saved_place_model.dart';
import '../models/way_to_go_category.dart';
import '../views/widgets/parcel_coming_soon_sheet.dart';

class HomeController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final currentTab = 0.obs;
  final isLoading = false.obs;

  // Live Map Vehicles Roaming Animation Controller
  late final AnimationController mapVehiclesAnim;

  // 1. User Greeting & Current Pickup Location
  final userName = ''.obs;
  final userPhone = ''.obs;
  final userEmail = ''.obs;
  final userPhotoUrl = ''.obs;
  final walletBalance = 0.0.obs;
  final pendingDue = 0.0.obs;

  String get formattedUserPhone {
    final raw = userPhone.value.trim();
    if (raw.isEmpty) return '';
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '+91 ${digits.substring(0, 5)} ${digits.substring(5)}';
    }
    if (digits.length == 12 && digits.startsWith('91')) {
      final local = digits.substring(2);
      return '+91 ${local.substring(0, 5)} ${local.substring(5)}';
    }
    return raw;
  }
  final pickupLocation = ''.obs;
  final destinationLocation = ''.obs;
  final pickupLat = RxnDouble();
  final pickupLng = RxnDouble();
  final destinationLat = RxnDouble();
  final destinationLng = RxnDouble();
  final showCurrentLocationCallout = false.obs;
  final searchController = TextEditingController();
  final isNotificationEnabled = true.obs;
  final completedDestinations = <Map<String, dynamic>>[].obs;
  final homeAdBanners = <AdBannerItem>[].obs;

  static const String _completedDestKey = 'completed_ride_destinations';
  static const String _cachedOffersKey = 'cached_home_offers';
  static const String _cachedPickupKey = 'cached_pickup_address';

  String get greetingText {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning, ${userName.value}';
    } else if (hour < 17) {
      return 'Good afternoon, ${userName.value}';
    } else {
      return 'Good evening, ${userName.value}';
    }
  }

  // 4. "Choose a way to go" Categories (Discovery Shortcuts)
  // Selected category index (default -1: no car selected initially)
  final selectedCategoryIndex = (-1).obs;

  final List<WayToGoCategory> categories = const [
    WayToGoCategory(id: 'bike', name: 'Go Bike'),
    WayToGoCategory(id: 'mini', name: 'Go Mini'),
    WayToGoCategory(id: 'ac', name: 'Go AC'),
    WayToGoCategory(
      id: 'sedan',
      name: 'Go Sedan',
      isRecommended: true,
      badgeText: 'Recommended',
    ),
    WayToGoCategory(id: 'premium', name: 'Go Premium'),
    WayToGoCategory(id: 'intercity', name: 'Go Intercity'),
    WayToGoCategory(id: 'parcel', name: 'Go Parcel'),
  ];

  // Legacy ride index compatibility for BookingView
  final selectedRideIndex = 3.obs;

  // Parcel Coming Soon
  final isParcelNotified = false.obs;

  // Live offers from backend (loaded immediately from GetStorage cache, synced silently)
  final offersForYou = <PromoOfferModel>[].obs;
  final selectedOfferFilter = 0.obs;
  List<RideServiceModel> get rideServices => HomeMockData.rideServices;
  List<SavedPlaceModel> get savedPlaces => HomeMockData.savedPlaces;
  List<RecentSearchModel> get recentSearches => HomeMockData.recentSearches;

  RideServiceModel? get selectedService {
    if (selectedRideIndex.value >= 0 &&
        selectedRideIndex.value < rideServices.length) {
      return rideServices[selectedRideIndex.value];
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    mapVehiclesAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );

    // In unit/widget tests, set a static snapshot progress so pumpAndSettle does not timeout
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains(
      'Test',
    );
    if (isTest) {
      mapVehiclesAnim.value = 0.35;
    } else {
      mapVehiclesAnim.repeat();
      final storedUser = fn_cfg.getBox.read(fn_cfg.USER_DATA);
      if (storedUser is Map) {
        final name = (storedUser['name'] ?? '').toString().trim();
        if (name.isNotEmpty) userName.value = name;
        final phone = (storedUser['phone'] ?? '').toString().trim();
        if (phone.isNotEmpty) userPhone.value = phone;
        final email = (storedUser['email'] ?? '').toString().trim();
        if (email.isNotEmpty) userEmail.value = email;
        final photo = (storedUser['profile_photo'] ?? '').toString().trim();
        if (photo.isNotEmpty) userPhotoUrl.value = photo;
        final wBal = double.tryParse('${storedUser['wallet_balance'] ?? ''}');
        if (wBal != null) walletBalance.value = wBal;
      }
    }

    loadHomeData();
    _initLocationAfterLogin();
  }

  /// Request location & notification permissions after login, then fetch live location
  Future<void> _initLocationAfterLogin() async {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains(
      'Test',
    );
    if (isTest) return;
    await Future.delayed(const Duration(milliseconds: 350));
    try {
      final notifStatus = await Permission.notification.status;
      if (notifStatus.isDenied) {
        await Permission.notification.request();
      }
    } catch (_) {}
    await checkDeviceLocationStatus(showPromptIfOff: true);
    await fetchOriginalLocation();
  }

  /// Fetch user's real original location via GPS and reverse-geocode to address
  Future<void> fetchOriginalLocation() async {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains(
      'Test',
    );
    if (isTest) return;
    try {
      if (Get.isRegistered<LocationService>()) {
        final loc = Get.find<LocationService>();
        final pos = await loc.fetchOriginalLocation(askPermission: false);
        if (pos != null && loc.liveAddress.value.isNotEmpty) {
          pickupLocation.value = loc.liveAddress.value;
          fn_cfg.getBox.write(_cachedPickupKey, loc.liveAddress.value);
        }
      }
    } catch (_) {}
  }

  /// Automatically check if device location (GPS) is ON or OFF
  Future<void> checkDeviceLocationStatus({bool showPromptIfOff = true}) async {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains(
      'Test',
    );
    if (isTest) return;
    try {
      if (Get.isRegistered<LocationService>()) {
        await Get.find<LocationService>().checkLocationStatus(
          showPromptIfOff: showPromptIfOff,
        );
      } else {
        final status = await Permission.location.status;
        if (!status.isGranted) {
          await Permission.location.request();
        }
      }
    } catch (_) {}
  }

  Future<void> loadHomeData() async {
    _loadCompletedDestinations();
    _loadCachedOffers();
    _loadCachedPickup();
    if (Get.isRegistered<ShimmerAnimationController>()) {
      Get.find<ShimmerAnimationController>().stop();
    }
    await Future.wait([
      fetchUserProfile(),
      fetchLiveOffers(),
      fetchLiveAdBanners(),
      _precacheVehicleIcons(),
    ]);
  }

  Future<void> fetchUserProfile() async {
    try {
      final token = fn_cfg.getBox.read(fn_cfg.USER_TOKEN)?.toString() ?? '';
      if (token.isEmpty) return;
      final res = await http
          .get(
            Uri.parse('${fn_cfg.BASE_URL}/app/api/user/auth/profile'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));
      if (!res.body.trimLeft().startsWith('{')) return;
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        final d = decoded['data'] as Map<String, dynamic>;
        final n = (d['name'] ?? '').toString().trim();
        if (n.isNotEmpty) userName.value = n;
        final ph = (d['phone'] ?? '').toString().trim();
        if (ph.isNotEmpty) userPhone.value = ph;
        final em = (d['email'] ?? '').toString().trim();
        userEmail.value = em;
        userPhotoUrl.value = (d['profile_photo'] ?? '').toString().trim();
        walletBalance.value = double.tryParse('${d['wallet_balance'] ?? 0}') ?? 0.0;
        pendingDue.value = double.tryParse('${d['pending_due'] ?? 0}') ?? 0.0;
        fn_cfg.getBox.write(fn_cfg.USER_DATA, d);
      }
    } catch (_) {}
  }

  Future<void> _precacheVehicleIcons() async {
    try {
      final res = await http
          .get(Uri.parse('${fn_cfg.BASE_URL}/app/api/vehicles/list'))
          .timeout(const Duration(seconds: 8));
      if (!res.body.trimLeft().startsWith('{')) return;
      final decoded = jsonDecode(res.body);
      final list = decoded is Map ? (decoded['data']?['vehicles'] ?? decoded['data']) : null;
      if (list is! List) return;
      final ctx = Get.context;
      if (ctx == null) return;
      for (final item in list) {
        if (item is Map) {
          final url = (item['icon_image'] ?? '').toString().trim();
          if (url.startsWith('http') && ctx.mounted) {
            precacheImage(NetworkImage(url), ctx);
          }
        }
      }
    } catch (_) {}
  }

  Future<void> fetchLiveAdBanners({String placement = 'home_banner'}) async {
    final items = await UserAdsService.instance.fetchAds(placement: placement);
    if (items.isNotEmpty) {
      homeAdBanners.assignAll(items);
      UserAdsService.instance.trackImpressionOnce(items.first.id);
    } else {
      homeAdBanners.clear();
    }
  }

  void dismissAdBanner(int adId) {
    homeAdBanners.removeWhere((a) => a.id == adId);
  }

  void _loadCachedPickup() {
    if (pickupLocation.value.isNotEmpty) return;
    final cached = fn_cfg.getBox.read(_cachedPickupKey)?.toString() ?? '';
    if (cached.isNotEmpty) {
      pickupLocation.value = cached;
    }
  }

  void _loadCachedOffers() {
    try {
      final raw = fn_cfg.getBox.read(_cachedOffersKey);
      if (raw is List && raw.isNotEmpty) {
        final parsed = raw
            .whereType<Map>()
            .map((e) => PromoOfferModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (parsed.isNotEmpty) {
          offersForYou.assignAll(parsed);
        }
      }
    } catch (_) {}
  }

  Future<void> fetchLiveOffers({double? amount, String? vehicleType}) async {
    final liveOffers = await UserOffersService.instance.fetchOffersResult(
      amount: amount,
      vehicleType: vehicleType,
    );
    if (liveOffers != null) {
      offersForYou.assignAll(liveOffers);
      if (amount == null && vehicleType == null) {
        fn_cfg.getBox.write(
          _cachedOffersKey,
          liveOffers.map((o) => o.toJson()).toList(),
        );
      }
    }
  }

  void selectTab(int index) {
    currentTab.value = index;
  }

  void selectCategory(int index) {
    selectedCategoryIndex.value = index;
    if (index >= 0 &&
        index < categories.length &&
        categories[index].id == 'parcel') {
      showParcelComingSoon();
      return;
    }
    // Map category selection to booking service
    if (index == 0) selectedRideIndex.value = 0; // bike
    if (index == 1) selectedRideIndex.value = 2; // mini
    if (index == 2) selectedRideIndex.value = 2; // ac
    if (index == 3) selectedRideIndex.value = 3; // sedan
    if (index == 4) selectedRideIndex.value = 3; // premium
  }

  void showParcelComingSoon() {
    ParcelComingSoonSheet.show();
  }

  void toggleParcelWaitlist() {
    isParcelNotified.value = !isParcelNotified.value;
    if (isParcelNotified.value) {
      Get.snackbar(
        'Priority Waitlist Confirmed! 📦',
        "You'll be the first to know the moment Go Parcel launches.",
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFF075B30),
        colorText: Colors.white,
        borderRadius: 14,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      );
    }
  }

  void selectRideService(int index) {
    selectedRideIndex.value = index;
  }

  void clearSelectedCategory() {
    selectedCategoryIndex.value = -1;
  }

  void updatePickupLocation(String newPickup) {
    pickupLocation.value = newPickup;
  }

  Future<void> locateCurrentPosition() async {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains(
      'Test',
    );
    if (!isTest && Get.isRegistered<LocationService>()) {
      final loc = Get.find<LocationService>();
      final isEnabled = await loc.checkLocationStatus(showPromptIfOff: true);
      if (!isEnabled) return;

      final pos = await loc.fetchOriginalLocation();
      if (pos != null && loc.liveAddress.value.isNotEmpty) {
        pickupLocation.value = loc.liveAddress.value;
      }
    }

    showCurrentLocationCallout.value = true;
    HapticFeedback.mediumImpact();
    AppConfig.showSuccess(
      title: 'Original Location Fetched',
      message: 'Pickup set to ${pickupLocation.value}',
    );
    Future.delayed(const Duration(seconds: 4), () {
      showCurrentLocationCallout.value = false;
    });
  }

  // 3. Floating "Where are you going?" search card action: opens Plan a Ride screen
  void openDestinationSearch({bool isChangingPickup = false}) {
    Get.toNamed(
      Routes.PLAN_RIDE,
      arguments: {'isChangingPickup': isChangingPickup},
    );
  }

  void _loadCompletedDestinations() {
    try {
      final raw = fn_cfg.getBox.read(_completedDestKey);
      if (raw is List) {
        completedDestinations.assignAll(
          raw
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList(),
        );
      }
    } catch (_) {}
  }

  void recordCompletedDestination({
    required String address,
    double? lat,
    double? lng,
  }) {
    final clean = address.trim();
    if (clean.isEmpty) return;

    final updated = completedDestinations
        .where(
          (item) =>
              (item['address'] ?? '').toString().toLowerCase() !=
              clean.toLowerCase(),
        )
        .toList();

    updated.insert(0, <String, dynamic>{
      'address': clean,
      'lat': ?lat,
      'lng': ?lng,
    });

    if (updated.length > 3) {
      updated.removeRange(3, updated.length);
    }

    completedDestinations.assignAll(updated);
    fn_cfg.getBox.write(_completedDestKey, updated);
  }

  void selectDestinationAndBook(String destination) {
    destinationLocation.value = destination;
    openBooking(destination: destination);
  }

  void selectRecentSearch(RecentSearchModel search) {
    destinationLocation.value = search.title;
    openBooking(destination: search.title);
  }

  void selectSavedPlace(SavedPlaceModel place) {
    if (place.address != null && place.address!.isNotEmpty) {
      destinationLocation.value = place.address!;
      openBooking(destination: place.address!);
    } else {
      _promptAddAddress(place);
    }
  }

  void _promptAddAddress(SavedPlaceModel place) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add ${place.title} Address',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202522),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Enter complete ${place.title.toLowerCase()} address',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              onSubmitted: (val) {
                if (val.trim().isNotEmpty) {
                  destinationLocation.value = val.trim();
                  Get.back();
                  openBooking(destination: val.trim());
                }
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF075B30),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Save Address',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void openBooking({String? pickup, String? destination, int? categoryIndex}) {
    final catIdx = categoryIndex ?? selectedCategoryIndex.value;
    final RideServiceModel service =
        (catIdx >= 0 && catIdx < rideServices.length)
        ? rideServices[catIdx]
        : (selectedService ?? rideServices.first);

    Get.toNamed(
      Routes.BOOKING,
      arguments: {
        'pickup': pickup ?? pickupLocation.value,
        'destination': destination ?? destinationLocation.value,
        'service': service,
      },
    )?.then((_) => clearSelectedCategory());
  }

  void toggleNotifications(bool value) {
    isNotificationEnabled.value = value;
    Get.snackbar(
      value ? 'Notifications Enabled' : 'Notifications Disabled',
      value
          ? 'You will receive ride status alerts and offers.'
          : 'Ride status alerts and promo offers are muted.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: value
          ? const Color(0xFF075B30)
          : const Color(0xFF171A18),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void showSafetySheet() {
    SosSafetySheet.show();
  }

  @override
  void onClose() {
    mapVehiclesAnim.dispose();
    searchController.dispose();
    super.onClose();
  }
}
