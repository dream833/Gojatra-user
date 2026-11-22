import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:gojtrauser/app/data/config/appcolor.dart';
import 'package:gojtrauser/app/data/services/location_service.dart';
import '../../../routes/app_pages.dart';
import '../../../widgets/app_shimmer.dart';
import '../models/home_mock_data.dart';
import '../models/promo_offer_model.dart';
import '../models/recent_search_model.dart';
import '../models/ride_service_model.dart';
import '../models/saved_place_model.dart';
import '../models/way_to_go_category.dart';
import '../views/widgets/home_journey_planner_sheet.dart';
import '../views/widgets/parcel_coming_soon_sheet.dart';

class HomeController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final currentTab = 0.obs;
  final isLoading = true.obs;

  // Live Map Vehicles Roaming Animation Controller
  late final AnimationController mapVehiclesAnim;

  // 1. User Greeting & Current Pickup Location
  final userName = 'SBS'.obs;
  final pickupLocation = 'Salt Lake, Kolkata'.obs;
  final destinationLocation = 'Park Street, Kolkata'.obs;
  final showCurrentLocationCallout = false.obs;
  final searchController = TextEditingController();
  final isNotificationEnabled = true.obs;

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

  // Static mock collections
  List<PromoOfferModel> get offersForYou => HomeMockData.offersForYou;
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
    }

    loadHomeData();
    checkDeviceLocationStatus(showPromptIfOff: false);
  }

  /// Automatically check if device location (GPS) is ON or OFF
  Future<void> checkDeviceLocationStatus({bool showPromptIfOff = true}) async {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (isTest) return;
    try {
      if (Get.isRegistered<LocationService>()) {
        await Get.find<LocationService>().checkLocationStatus(showPromptIfOff: showPromptIfOff);
      } else {
        final status = await Permission.location.status;
        if (!status.isGranted) {
          await Permission.location.request();
        }
      }
    } catch (_) {}
  }

  Future<void> loadHomeData() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 1000));
    isLoading.value = false;
    if (Get.isRegistered<ShimmerAnimationController>()) {
      Get.find<ShimmerAnimationController>().stop();
    }
  }

  void selectTab(int index) {
    currentTab.value = index;
  }

  void selectCategory(int index) {
    selectedCategoryIndex.value = index;
    if (index >= 0 && index < categories.length && categories[index].id == 'parcel') {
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
        snackPosition: SnackPosition.BOTTOM,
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
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (!isTest && Get.isRegistered<LocationService>()) {
      final isEnabled = await Get.find<LocationService>().checkLocationStatus(showPromptIfOff: true);
      if (!isEnabled) return;
    }

    showCurrentLocationCallout.value = true;
    HapticFeedback.mediumImpact();
    Get.rawSnackbar(
      messageText: Row(
        children: [
          const Icon(Icons.my_location_rounded, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Current location: ${pickupLocation.value}',
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: AppColors.nearBlack.withOpacity(0.92),
      borderRadius: 12,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
    );
    Future.delayed(const Duration(seconds: 4), () {
      showCurrentLocationCallout.value = false;
    });
  }

  // 3. Floating "Where are you going?" search card action: opens Journey Planner
  void openDestinationSearch({bool isChangingPickup = false}) {
    if (Get.context != null) {
      HomeJourneyPlannerSheet.show(
        Get.context!,
        this,
        isChangingPickup: isChangingPickup,
      );
    } else {
      openBooking();
    }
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
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: value ? const Color(0xFF075B30) : const Color(0xFF171A18),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void showSafetySheet() {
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
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF075B30).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Iconsax.shield_tick, color: Color(0xFF075B30), size: 28),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Reliable Rides, Clear Fares',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF202522)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              '• 100% verified captains with complete document screening\n'
              '• Upfront pricing with zero hidden charges\n'
              '• Live GPS route tracking & emergency SOS button\n'
              '• 24/7 dedicated local Kolkata support team',
              style: TextStyle(fontSize: 13.5, height: 1.5, color: Color(0xFF555555)),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF075B30),
                minimumSize: const Size(double.infinity, 46),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Got it', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void onClose() {
    mapVehiclesAnim.dispose();
    searchController.dispose();
    super.onClose();
  }
}
