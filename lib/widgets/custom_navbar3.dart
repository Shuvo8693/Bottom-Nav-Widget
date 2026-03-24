// ═══════════════════════════════════════════════════════════════
//  MULTI-ROLE BOTTOM NAV — JWT PAYLOAD INTEGRATION
//  Role comes from decoded JWT token string → mapped to enum
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

// ───────────────────────────────────────────────────────────────
// 1.  USER ROLE ENUM
//     Names must match your JWT role strings (case-insensitive)
//     JWT: "admin"  → UserRole.admin
//     JWT: "user"   → UserRole.user
//     JWT: "guest"  → UserRole.guest
// ───────────────────────────────────────────────────────────────

enum UserRole { admin, user, guest }


// ───────────────────────────────────────────────────────────────
// 2.  NAV ITEM MODEL
// ───────────────────────────────────────────────────────────────

class NavItemModel {
  final String label;
  final String activeIconPath;
  final String inactiveIconPath;
  final Widget screen;

  const NavItemModel({
    required this.label,
    required this.activeIconPath,
    required this.inactiveIconPath,
    required this.screen,
  });
}


// ───────────────────────────────────────────────────────────────
// 3.  NAV CONFIG — one place to define tabs per role
// ───────────────────────────────────────────────────────────────

class NavConfig {
  static Map<UserRole, List<NavItemModel>> get itemsByRole => {

    // ── ADMIN: 4 tabs ─────────────────────────────────────────
    UserRole.admin: [
      NavItemModel(
        label: 'Dashboard',
        activeIconPath: 'assets/icons/dashboard_filled.svg',
        inactiveIconPath: 'assets/icons/dashboard_outline.svg',
        screen: const _PlaceholderScreen(
          label: 'Dashboard', subtitle: 'Admin',
          color: Color(0xFF6C63FF), icon: Icons.dashboard_rounded,
        ),
      ),
      NavItemModel(
        label: 'Sites',
        activeIconPath: 'assets/icons/plan_filled.svg',
        inactiveIconPath: 'assets/icons/plan_outline.svg',
        screen: const _PlaceholderScreen(
          label: 'Sites', subtitle: 'Admin',
          color: Color(0xFF3ECFCF), icon: Icons.map_rounded,
        ),
      ),
      NavItemModel(
        label: 'Users',
        activeIconPath: 'assets/icons/users_filled.svg',
        inactiveIconPath: 'assets/icons/users_outline.svg',
        screen: const _PlaceholderScreen(
          label: 'Users', subtitle: 'Admin',
          color: Color(0xFFFF9F43), icon: Icons.group_rounded,
        ),
      ),
      NavItemModel(
        label: 'Profile',
        activeIconPath: 'assets/icons/person_filled.svg',
        inactiveIconPath: 'assets/icons/person_outline.svg',
        screen: const _PlaceholderScreen(
          label: 'Profile', subtitle: 'Admin',
          color: Color(0xFFFF6584), icon: Icons.person_rounded,
        ),
      ),
    ],

    // ── USER: 3 tabs ──────────────────────────────────────────
    UserRole.user: [
      NavItemModel(
        label: 'Home',
        activeIconPath: 'assets/icons/home_filled.svg',
        inactiveIconPath: 'assets/icons/home_outline.svg',
        screen: const _PlaceholderScreen(
          label: 'Home', subtitle: 'User',
          color: Color(0xFF6C63FF), icon: Icons.home_rounded,
        ),
      ),
      NavItemModel(
        label: 'Sites',
        activeIconPath: 'assets/icons/plan_filled.svg',
        inactiveIconPath: 'assets/icons/plan_outline.svg',
        screen: const _PlaceholderScreen(
          label: 'Sites', subtitle: 'User',
          color: Color(0xFF3ECFCF), icon: Icons.map_rounded,
        ),
      ),
      NavItemModel(
        label: 'Profile',
        activeIconPath: 'assets/icons/person_filled.svg',
        inactiveIconPath: 'assets/icons/person_outline.svg',
        screen: const _PlaceholderScreen(
          label: 'Profile', subtitle: 'User',
          color: Color(0xFFFF6584), icon: Icons.person_rounded,
        ),
      ),
    ],

    // ── GUEST: 2 tabs ─────────────────────────────────────────
    UserRole.guest: [
      NavItemModel(
        label: 'Browse',
        activeIconPath: 'assets/icons/explore_filled.svg',
        inactiveIconPath: 'assets/icons/explore_outline.svg',
        screen: const _PlaceholderScreen(
          label: 'Browse', subtitle: 'Guest',
          color: Color(0xFF43C6AC), icon: Icons.explore_rounded,
        ),
      ),
      NavItemModel(
        label: 'Sign In',
        activeIconPath: 'assets/icons/login_filled.svg',
        inactiveIconPath: 'assets/icons/login_outline.svg',
        screen: const _PlaceholderScreen(
          label: 'Sign In', subtitle: 'Guest',
          color: Color(0xFFFF6584), icon: Icons.login_rounded,
        ),
      ),
    ],
  };
}


// ───────────────────────────────────────────────────────────────
// 4.  SHELL CONTROLLER
//     Calls your getPayloadValue() on init — fully automatic
// ───────────────────────────────────────────────────────────────

class ShellController3 extends GetxController {
  // ── observable state ─────────────────────────────────────────
  final Rx<UserRole> currentRole = UserRole.guest.obs;
  final RxInt        currentIndex = 0.obs;
  final RxBool       isLoading    = true.obs;

  // ── JWT fields — accessible app-wide via Get.find ────────────
  final RxString userId = ''.obs;
  final RxString email  = ''.obs;

  // ── derived ───────────────────────────────────────────────────
  List<NavItemModel> get navItems =>
      NavConfig.itemsByRole[currentRole.value] ?? [];

  // ── lifecycle ─────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    _loadRoleFromToken();
  }

  // ── decode JWT and set role automatically ─────────────────────
  Future<void> _loadRoleFromToken() async {
    try {
      isLoading.value = true;

      // ↓ your existing function — no changes needed
      final payload = await getPayloadValue();

      userId.value = payload['userId'] ?? '';
      email.value  = payload['email']  ?? '';

      // JWT string → enum (case-insensitive, trims whitespace)
      setRoleFromString(payload['role'] ?? '');

    } catch (e) {
      debugPrint('⚠️  Token decode failed: $e');
      setRole(UserRole.guest); // safe fallback
    } finally {
      isLoading.value = false;
    }
  }

  // ── call after login to refresh role without full restart ─────
  Future<void> refreshRole() => _loadRoleFromToken();

  // ── tab switching ─────────────────────────────────────────────
  void goToTab(int index) {
    if (currentIndex.value == index) return;
    currentIndex.value = index;
  }

  // ── role switching ────────────────────────────────────────────
  void setRole(UserRole role) {
    currentRole.value  = role;
    currentIndex.value = 0; // always reset to first tab
  }

  void setRoleFromString(String roleStr) {
    final role = UserRole.values.firstWhereOrNull(
          (r) => r.name.toLowerCase() == roleStr.trim().toLowerCase(),
    );
    if (role != null) {
      setRole(role);
    } else {
      debugPrint('⚠️  Unknown JWT role "$roleStr" → defaulted to guest');
      setRole(UserRole.guest);
    }
  }

  // ── logout ────────────────────────────────────────────────────
  Future<void> logout() async {
    await PrefsHelper.remove('token');
    userId.value = '';
    email.value  = '';
    setRole(UserRole.guest);
    Get.offAllNamed(AppRoutes.login); // redirect to login
  }
}


// ───────────────────────────────────────────────────────────────
// 5.  SHELL SCREEN
// ───────────────────────────────────────────────────────────────

class ShellScreen3 extends StatelessWidget {
  ShellScreen3({super.key});

  final ShellController3 controller = Get.put(ShellController3());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Show full-screen loader while decoding token
      if (controller.isLoading.value) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      return Scaffold(
        extendBody: true,
        body: Obx(() {
          final safeIndex = controller.currentIndex.value
              .clamp(0, controller.navItems.length - 1);

          return IndexedStack(
            // ValueKey forces fresh screens when role changes
            key: ValueKey(controller.currentRole.value),
            index: safeIndex,
            children: controller.navItems
                .map((item) => item.screen)
                .toList(),
          );
        }),
        bottomNavigationBar: Obx(() => BottomNavBar(
            items: controller.navItems,
            currentIndex: controller.currentIndex.value,
            onTap: controller.goToTab,
          ),
        ),
      );
    });
  }
}


// ───────────────────────────────────────────────────────────────
// 6.  BOTTOM NAV BAR — pure display, zero logic
// ───────────────────────────────────────────────────────────────

class BottomNavBar extends StatelessWidget {
  final List<NavItemModel> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Color? backgroundColor;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? borderColor;

  const BottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.backgroundColor,
    this.activeColor,
    this.inactiveColor,
    this.borderColor,
  });

  Color get _bg       => backgroundColor ?? AppColors.bgColor;
  Color get _active   => activeColor     ?? AppColors.primaryColor;
  Color get _inactive => inactiveColor   ?? AppColors.textSecondary;
  Color get _border   => borderColor     ?? AppColors.primaryColor;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(8.r),
        child: Container(
          decoration: BoxDecoration(
            color: _bg,
            borderRadius: BorderRadius.circular(100.r),
            border: Border.all(color: _border, width: 1),
          ),
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              items.length,
                  (i) => _NavItem(
                item: items[i],
                isSelected: currentIndex == i,
                activeColor: _active,
                inactiveColor: _inactive,
                onTap: () => onTap(i),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final NavItemModel item;
  final bool isSelected;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _NavItem({
    required this.item,
    required this.isSelected,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? activeColor : inactiveColor;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              isSelected ? item.activeIconPath : item.inactiveIconPath,
              width: 20.r,
              height: 20.r,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            SizedBox(height: 2.h),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 12.sp,
                color: color,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// ───────────────────────────────────────────────────────────────
// 7.  YOUR EXISTING getPayloadValue() — no changes needed
//     Shown here for reference only
// ───────────────────────────────────────────────────────────────

// Future<Map<String, dynamic>> getPayloadValue() async {
//   final token = await PrefsHelper.getString('token');
//   final payloads = decodeJWT(token);
//   return {
//     'userId': payloads['user']    ?? '',
//     'role':   payloads['role']    ?? '',
//     'email':  payloads['email']   ?? '',
//   };
// }


// ───────────────────────────────────────────────────────────────
// 8.  STUBS — replace with your real implementations
// ───────────────────────────────────────────────────────────────

class AppColors {
  static const bgColor       = Color(0xFFFFFFFF);
  static const primaryColor  = Color(0xFF6C63FF);
  static const textSecondary = Color(0xFF9E9E9E);
}

class AppRoutes {
  static const login = '/login';
  static const shell = '/shell';
}

// Stub — replace with your real PrefsHelper
class PrefsHelper {
  static Future<String> getString(String key) async => '';
  static Future<void> remove(String key) async {}
}

// Stub — replace with your real JWT decode
Map<String, dynamic> decodeJWT(String token) => {};

// Stub — replace with your real getPayloadValue
Future<Map<String, dynamic>> getPayloadValue() async {
  final token = await PrefsHelper.getString('token');
  final payloads = decodeJWT(token);
  return {
    'userId': payloads['user']  ?? '',
    'role':   payloads['role']  ?? '',
    'email':  payloads['email'] ?? '',
  };
}



// ───────────────────────────────────────────────────────────────
// PLACEHOLDER SCREENS & LOGIN STUB (delete in real project)
// ───────────────────────────────────────────────────────────────

class _PlaceholderScreen extends StatelessWidget {
  final String label;
  final String subtitle;
  final Color color;
  final IconData icon;
  const _PlaceholderScreen({
    required this.label, required this.subtitle,
    required this.color, required this.icon,
  });
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color, size: 36),
            ),
            SizedBox(height: 16.h),
            Text(label, style: TextStyle(
                fontSize: 24.sp, fontWeight: FontWeight.w700, color: color)),
            SizedBox(height: 4.h),
            Text(subtitle, style: TextStyle(
                fontSize: 13.sp, color: Colors.grey)),
            SizedBox(height: 24.h),
            // Demo: logout button
            TextButton(
              onPressed: () => Get.find<ShellController3>().logout(),
              child: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginStub3 extends StatelessWidget {
  const LoginStub3({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Login Screen',
            style: TextStyle(fontSize: 20.sp)),
      ),
    );
  }
}