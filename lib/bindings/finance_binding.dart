import 'package:get/get.dart';

import '../controllers/finance_controller.dart';
import '../controllers/home_controller.dart';

class FinanceBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(FinanceController());
    Get.put(HomeController());
  }
}