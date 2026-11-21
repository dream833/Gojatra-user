import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../routes/app_pages.dart';
import '../../../widgets/app_shimmer.dart';
import '../models/promo_offer_model.dart';
import '../models/recent_search_model.dart';
import '../models/ride_service_model.dart';
import '../models/saved_place_model.dart';

class HomeController extends GetxController {
  final currentTab = 0.obs;
  final isLoading = true.obs;
  final pickupLocation = 'Salt Lake, Kolkata'.obs;
  final destinationLocation = 'Park Street, Kolkata'.obs;
  final userName = 'Sourav'.obs;
  final searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadHomeData();
  }

  Future<void> loadHomeData() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 1000));
    isLoading.value = false;
    if (Get.isRegistered<ShimmerAnimationController>()) {
      Get.find<ShimmerAnimationController>().stop();
    }
  }

  // Selected ride index (default 3: Prime Sedan)
  final selectedRideIndex = 3.obs;

  // Saved places list matching new design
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

  // Recent searches list matching new design
  final List<RecentSearchModel> recentSearches = const [
    RecentSearchModel(
      id: 'recent_1',
      title: 'Park Street, Kolkata',
      icon: Iconsax.clock,
    ),
  ];

  // Promotional offers matching new design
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
  ];

  // Available ride services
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

  RideServiceModel? get selectedService {
    if (selectedRideIndex.value >= 0 &&
        selectedRideIndex.value < rideServices.length) {
      return rideServices[selectedRideIndex.value];
    }
    return null;
  }

  void selectTab(int index) {
    currentTab.value = index;
  }

  void selectRideService(int index) {
    selectedRideIndex.value = index;
  }

  void updatePickupLocation(String newPickup) {
    pickupLocation.value = newPickup;
  }

  void openDestinationSearch() {
    openBooking(destination: destinationLocation.value);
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
      // Prompt user to add address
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
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
              child: const Text('Save Address', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void openBooking({String? destination}) {
    final service = selectedService ?? rideServices.first;
    Get.toNamed(
      Routes.BOOKING,
      arguments: {
        'pickup': pickupLocation.value,
        'destination': destination ?? destinationLocation.value,
        'service': service,
      },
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
                  'Ride With Confidence',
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
              '• Live GPS route tracking & emergency SOS button\n'
              '• Transparent meter & upfront fares with zero surge surprises\n'
              '• 24/7 dedicated local support team',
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
              child: const Text('Got it', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
