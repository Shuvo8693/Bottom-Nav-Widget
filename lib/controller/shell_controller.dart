import 'package:custom_nav_bar/widgets/BottomNavBar.dart';
import 'package:get/get.dart';
// ───────────────────────────────────────────────────────────────
// SHELL CONTROLLER
// ───────────────────────────────────────────────────────────────

class ShellController extends GetxController {
  final RxInt currentIndex = 0.obs;
  final Rx<UserRole> role;

  ShellController(UserRole initialRole) : role = initialRole.obs;

  void goToTab(int i) {
    if (currentIndex.value == i) return;
    currentIndex.value = i;
  }
}