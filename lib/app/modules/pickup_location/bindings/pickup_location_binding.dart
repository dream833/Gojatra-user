import 'package:get/get.dart';
import '../controllers/pickup_location_controller.dart';

class PickupLocationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PickupLocationController>(
      () => PickupLocationController(),
    );
  }
}
