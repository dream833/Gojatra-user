import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'promo_offer_model.dart';
import 'recent_search_model.dart';
import 'ride_service_model.dart';
import 'saved_place_model.dart';

/// Static and mock collections for Home module
class HomeMockData {
  static const List<PromoOfferModel> offersForYou = [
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

  static final List<RideServiceModel> rideServices = [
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

  static const List<SavedPlaceModel> savedPlaces = [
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

  static const List<RecentSearchModel> recentSearches = [
    RecentSearchModel(
      id: 'recent_1',
      title: 'Park Street, Kolkata',
      icon: Iconsax.clock,
    ),
  ];
}
