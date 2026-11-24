import 'package:get/get.dart';
import '../controllers/plan_ride_controller.dart';

class PlanRideBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlanRideController>(
      () => PlanRideController(),
    );
  }
}
