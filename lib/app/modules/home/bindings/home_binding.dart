import 'package:get/get.dart';
import '../../bottom_nav/controllers/bottom_nav_controller.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(),
    );
    Get.lazyPut<BottomNavController>(
      () => BottomNavController(),
    );
  }
}
