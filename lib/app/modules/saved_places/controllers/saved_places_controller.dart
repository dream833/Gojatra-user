import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../models/saved_place_model.dart';

class SavedPlacesController extends GetxController {
  final RxList<SavedPlaceModel> savedPlaces = <SavedPlaceModel>[
    const SavedPlaceModel(
      id: 'home',
      title: 'Home',
      address: 'Block CD, Sector 1, Salt Lake, Kolkata - 700064',
      landmark: 'Near City Centre 1 Metro',
      type: SavedPlaceType.home,
      isDefault: true,
    ),
    const SavedPlaceModel(
      id: 'work',
      title: 'Work',
      address: 'Ecospace Business Park, New Town, Action Area II, Kolkata - 700160',
      landmark: 'Tower 3B, 4th Floor',
      type: SavedPlaceType.work,
    ),
    const SavedPlaceModel(
      id: 'gym',
      title: 'Cult.Fit Gym',
      address: 'City Centre 1, DC Block, Sector 1, Bidhannagar, Kolkata',
      landmark: '3rd Floor Mall Wing',
      type: SavedPlaceType.gym,
    ),
    const SavedPlaceModel(
      id: 'parents',
      title: "Parents' House",
      address: 'Hridaypur Station Road, Barasat, North 24 Parganas, Kolkata',
      landmark: 'Opposite Railway Gate 2',
      type: SavedPlaceType.heart,
    ),
  ].obs;

  SavedPlaceModel? get homePlace =>
      savedPlaces.firstWhereOrNull((p) => p.type == SavedPlaceType.home);

  SavedPlaceModel? get workPlace =>
      savedPlaces.firstWhereOrNull((p) => p.type == SavedPlaceType.work);

  List<SavedPlaceModel> get otherPlaces => savedPlaces
      .where((p) => p.type != SavedPlaceType.home && p.type != SavedPlaceType.work)
      .toList();

  void openAddPlaceSheet() {
    Get.toNamed(Routes.ADD_NEW_PLACE);
  }

  void openEditPlaceSheet(SavedPlaceModel place) {
    Get.toNamed(Routes.ADD_NEW_PLACE, arguments: place);
  }

  void savePlace({
    String? id,
    required String title,
    required String address,
    String? landmark,
    required SavedPlaceType type,
  }) {
    if (id != null) {
      final index = savedPlaces.indexWhere((p) => p.id == id);
      if (index != -1) {
        savedPlaces[index] = savedPlaces[index].copyWith(
          title: title,
          address: address,
          landmark: landmark,
          type: type,
        );
        Get.snackbar(
          'Updated',
          '$title address has been updated.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF075B30),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 14,
          duration: const Duration(seconds: 2),
        );
        return;
      }
    }

    final newId = 'place_${DateTime.now().millisecondsSinceEpoch}';
    final newPlace = SavedPlaceModel(
      id: newId,
      title: title,
      address: address,
      landmark: landmark,
      type: type,
    );
    savedPlaces.add(newPlace);

    Get.snackbar(
      'Saved',
      '$title has been added to your saved places.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF075B30),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
    );
  }

  void deletePlace(String id) {
    final target = savedPlaces.firstWhereOrNull((p) => p.id == id);
    if (target != null) {
      savedPlaces.removeWhere((p) => p.id == id);
      Get.snackbar(
        'Removed',
        '${target.title} removed from saved places.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF171A18),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
        duration: const Duration(seconds: 2),
      );
    }
  }
}
