import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../data/config/appcolor.dart';
import '../../../routes/app_pages.dart';
import '../../../widgets/app_shimmer.dart';
import '../models/promo_offer_model.dart';
import '../models/recent_search_model.dart';
import '../models/ride_service_model.dart';
import '../models/saved_place_model.dart';
import '../views/widgets/home_journey_planner_sheet.dart';

/// Category shortcut discovery model
class WayToGoCategory {
  final String id;
  final String name;
  final String? badgeText;
  final bool isRecommended;

  const WayToGoCategory({
    required this.id,
    required this.name,
    this.badgeText,
    this.isRecommended = false,
  });
}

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

  // 6. Offers Section
  final List<PromoOfferModel> offersForYou = const [
    PromoOfferModel(
      code: 'FIRST75',
      title: '₹75 off your first ride',
      subtitle: 'Valid on first 3 trips',
      tag: 'NEW USER',
      cardColor: Color(0xFFEBF2ED),
      tagBgColor: Color(0xFFDAE8DE),
      tagTextColor: Color(0xFF075B30),
      gradientColors: [Color(0xFFEBF2ED), Color(0xFFDFE9DC)],
      icon: Iconsax.discount_shape,
    ),
    PromoOfferModel(
      code: 'CABSAVE20',
      title: 'Save 20% on cab rides',
      subtitle: 'Discount capped at ₹100',
      tag: 'CAB OFFER',
      cardColor: Color(0xFFF6F0E6),
      tagBgColor: Color(0xFFEFE4D4),
      tagTextColor: Color(0xFF7B5226),
      gradientColors: [Color(0xFFF6F0E6), Color(0xFFEBE0D2)],
      icon: Iconsax.gift,
    ),
    PromoOfferModel(
      code: 'SEDAN50',
      title: 'Flat ₹50 off on Sedans',
      subtitle: 'On Prime Sedan bookings',
      tag: 'SEDAN DEAL',
      cardColor: Color(0xFFE8F1EC),
      tagBgColor: Color(0xFFD6E8DE),
      tagTextColor: Color(0xFF075B30),
      gradientColors: [Color(0xFFE8F1EC), Color(0xFFDDEEE5)],
      icon: Iconsax.car,
    ),
  ];

  // Ride services for Booking module
  final List<RideServiceModel> rideServices = [
    const RideServiceModel(
      id: 'bike',
      name: 'Bike',
      description: 'Quick solo commute',
      icon: Iconsax.routing,
      eta: '2 min',
      price: 35.0,
      capacity: 1,
      isRecommended: false,
    ),
    const RideServiceModel(
      id: 'auto',
      name: 'Auto',
      description: 'Doorstep pickup',
      icon: Iconsax.car,
      eta: '3 min',
      price: 65.0,
      capacity: 3,
      isRecommended: false,
    ),
    const RideServiceModel(
      id: 'mini',
      name: 'Mini',
      description: 'Comfortable AC ride',
      icon: Iconsax.car,
      eta: '4 min',
      price: 129.0,
      capacity: 4,
      isRecommended: false,
    ),
    const RideServiceModel(
      id: 'prime_sedan',
      name: 'Prime Sedan',
      description: 'Spacious sedan & top captains',
      icon: Iconsax.car,
      eta: '5 min',
      price: 189.0,
      capacity: 4,
      isRecommended: true,
      badgeText: 'Recommended',
    ),
  ];

  // Saved places list
  final List<SavedPlaceModel> savedPlaces = const [
    SavedPlaceModel(
      id: 'home',
      title: 'Home',
      subtitle: 'Add your home address',
      icon: Iconsax.home_2,
    ),
    SavedPlaceModel(
      id: 'work',
      title: 'Work',
      subtitle: 'Add your work address',
      icon: Iconsax.briefcase,
    ),
  ];

  // Recent searches list
  final List<RecentSearchModel> recentSearches = const [
    RecentSearchModel(
      id: 'recent_1',
      title: 'Park Street, Kolkata',
      icon: Iconsax.clock,
    ),
  ];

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
    requestLocationPermission();
  }

  Future<void> requestLocationPermission() async {
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains(
      'Test',
    );
    if (isTest) return;
    try {
      final status = await Permission.location.status;
      if (!status.isGranted) {
        await Permission.location.request();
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
    // Map category selection to booking service
    if (index == 0) selectedRideIndex.value = 0; // bike
    if (index == 1) selectedRideIndex.value = 2; // mini
    if (index == 2) selectedRideIndex.value = 2; // ac
    if (index == 3) selectedRideIndex.value = 3; // sedan
    if (index == 4) selectedRideIndex.value = 3; // premium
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

  void locateCurrentPosition() {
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
    )?.then((_) {
      // Once back on the home screen, release the state: no car will be selected
      clearSelectedCategory();
    });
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
                  child: const Icon(
                    Iconsax.shield_tick,
                    color: Color(0xFF075B30),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Reliable Rides, Clear Fares',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF202522),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              '• 100% verified captains with complete document screening\n'
              '• Upfront pricing with zero hidden charges\n'
              '• Live GPS route tracking & emergency SOS button\n'
              '• 24/7 dedicated local Kolkata support team',
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: Color(0xFF555555),
              ),
            ),
            const SizedBox(height: 20),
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
                'Got it',
                style: TextStyle(color: Colors.white),
              ),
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
