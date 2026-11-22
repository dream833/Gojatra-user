import 'package:get/get.dart';
import '../controllers/add_new_place_controller.dart';

class AddNewPlaceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddNewPlaceController>(
      () => AddNewPlaceController(),
    );
  }
}
