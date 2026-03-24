// ═══════════════════════════════════════════════════════════════
//  FILE STRUCTURE
//  lib/
//  ├── core/
//  │   └── models/
//  │       └── nav_item_model.dart          ← unified data model
//  ├── features/
//  │   └── shell/
//  │       ├── shell_controller.dart        ← navigation logic
//  │       ├── shell_screen.dart            ← IndexedStack host
//  │       └── widgets/
//  │           └── bottom_nav_bar.dart      ← pure display widget
// ═══════════════════════════════════════════════════════════════


// ───────────────────────────────────────────────────────────────
// 1.  nav_item_model.dart
//     Single source of truth — no parallel lists anywhere
// ───────────────────────────────────────────────────────────────

// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

// ── model ───────────────────────────────────────────────────────

class NavItemModel {
  final String label;
  final String activeIconPath;   // filled / selected SVG asset path
  final String inactiveIconPath; // outline / default SVG asset path
  final Widget screen;           // the actual page this tab hosts

  const NavItemModel({
    required this.label,
    required this.activeIconPath,
    required this.inactiveIconPath,
    required this.screen,
  });
}


// ───────────────────────────────────────────────────────────────
// 2.  shell_controller.dart
//     All navigation logic lives here — zero routing code in UI
// ───────────────────────────────────────────────────────────────

class ShellController extends GetxController {
  // Observable index — widgets react automatically
  final RxInt currentIndex = 0.obs;

  /// Switch tab only when needed; IndexedStack keeps pages alive.
  void goToTab(int index) {
    if (currentIndex.value == index) return;
    currentIndex.value = index;
  }

/// Optional: jump to a specific tab from anywhere in the app
///   Get.find<ShellController>().goToTab(2);
}


// ───────────────────────────────────────────────────────────────
// 3.  shell_screen.dart
//     Hosts all tab screens via IndexedStack — no rebuilds,
//     no lost scroll position, no state destruction on tab switch
// ───────────────────────────────────────────────────────────────

class ShellScreen extends StatelessWidget {
  ShellScreen({super.key});

  // Register controller once at shell level
  final ShellController controller = Get.put(ShellController());

  // ── declare nav items here — ONE place, fully typed ──────────
  // Replace placeholder screens with your real page widgets.
  // Replace asset paths with your actual Assets.icons.xxx.path values.
  final List<NavItemModel> _items = [
    NavItemModel(
      label: 'Home',
      activeIconPath: 'assets/icons/home_filled.svg',    // ← your path
      inactiveIconPath: 'assets/icons/home_outline.svg', // ← your path
      screen: const _PlaceholderScreen(label: 'Home', color: Color(0xFF6C63FF)),
    ),
    NavItemModel(
      label: 'Sites',
      activeIconPath: 'assets/icons/plan_filled.svg',
      inactiveIconPath: 'assets/icons/plan_outline.svg',
      screen: const _PlaceholderScreen(label: 'Sites', color: Color(0xFF3ECFCF)),
    ),
    NavItemModel(
      label: 'Profile',
      activeIconPath: 'assets/icons/person_filled.svg',
      inactiveIconPath: 'assets/icons/person_outline.svg',
      screen: const _PlaceholderScreen(label: 'Profile', color: Color(0xFFFF6584)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      // IndexedStack keeps all screens mounted — tabs are instant,
      // scroll positions and local state are preserved.
      body: Obx(() => IndexedStack(
          index: controller.currentIndex.value,
          children: _items.map((item) => item.screen).toList(),
        ),
      ),
      bottomNavigationBar: Obx(() => BottomNavBar(
          items: _items,
          currentIndex: controller.currentIndex.value,
          onTap: controller.goToTab,
        ),
      ),
    );
  }
}


// ───────────────────────────────────────────────────────────────
// 4.  bottom_nav_bar.dart
//     Pure display widget — zero routing, zero business logic.
//     Receives everything it needs via constructor.
// ───────────────────────────────────────────────────────────────

class BottomNavBar extends StatelessWidget {
  final List<NavItemModel> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  // Theming — all optional with sensible defaults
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
        padding: EdgeInsets.all(8.r),   // .r for dimensions, not .sp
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
              items.length, (index) => _NavItem(
                item: items[index],
                isSelected: currentIndex == index,
                activeColor: _active,
                inactiveColor: _inactive,
                onTap: () => onTap(index),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


// ── private nav item — extracted to its own widget for clarity ──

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
    final iconPath = isSelected ? item.activeIconPath : item.inactiveIconPath;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque, // larger tap area, no gap misses
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              iconPath,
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
                fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// ───────────────────────────────────────────────────────────────
// 5.  app_colors.dart stub — replace with your real AppColors
// ───────────────────────────────────────────────────────────────

class AppColors {
  static const Color bgColor        = Color(0xFFFFFFFF);
  static const Color primaryColor   = Color(0xFF6C63FF);
  static const Color textSecondary  = Color(0xFF9E9E9E);
}


// ───────────────────────────────────────────────────────────────
// 6.  Placeholder screens for demo — delete in your real project
// ───────────────────────────────────────────────────────────────

class _PlaceholderScreen extends StatelessWidget {
  final String label;
  final Color color;
  const _PlaceholderScreen({required this.label, required this.color});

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
              child: Icon(Icons.check_rounded, color: color, size: 36),
            ),
            const SizedBox(height: 16),
            Text(
              label,
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'State is preserved when switching tabs',
              style: TextStyle(
                fontSize: 13.sp,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// ───────────────────────────────────────────────────────────────
// 7.  App entry + router — how ShellScreen fits in GetX routing
// ───────────────────────────────────────────────────────────────
//
//  In app_router.dart, register shell as a named route:
//
//  GetPage(
//    name: AppRoutes.shell,
//    page: () => ShellScreen(),
//  ),
//
//  After login, navigate once:
//    Get.offAllNamed(AppRoutes.shell);
//
//  Then tab switching is handled internally by ShellController —
//  no more Get.offAllNamed on every tab tap.
//
//  To jump to a tab from any screen in the app:
//    Get.find<ShellController>().goToTab(1);
// ───────────────────────────────────────────────────────────────

