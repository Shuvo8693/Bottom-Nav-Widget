import 'package:custom_nav_bar/controller/shell_controller.dart';
import 'package:custom_nav_bar/views/category_screen.dart';
import 'package:custom_nav_bar/views/home_screen.dart';
import 'package:custom_nav_bar/views/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';



// ───────────────────────────────────────────────────────────────
// ROLE ENUM
// ───────────────────────────────────────────────────────────────

enum UserRole { admin, user }

// ───────────────────────────────────────────────────────────────
// SHELL SCREEN — role-aware IndexedStack + bottom nav
// ───────────────────────────────────────────────────────────────

class ShellScreen extends StatelessWidget {
  final UserRole role;
  ShellScreen({super.key, required this.role});

  late final ShellController ctrl = Get.put(ShellController(role));

  List<Widget> get _screens => [
    HomeScreen(role: role),
    CategoryScreen(role: role),
    const ProfileScreen(),
  ];

  List<_NavData> get _navItems => [
    _NavData(icon: Icons.home_rounded,     label: 'Home'),
    _NavData(icon: Icons.grid_view_rounded, label: 'Category'),
    _NavData(icon: Icons.person_rounded,   label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final color =
    role == UserRole.admin ? const Color(0xFF5C6BC0) : const Color(0xFF26A69A);

    return Scaffold(
      extendBody: true,
      body: Obx(() => IndexedStack(
        index: ctrl.currentIndex.value,
        children: _screens,
      )),
      bottomNavigationBar: Obx(() => _BottomNavBar(
          items: _navItems,
          currentIndex: ctrl.currentIndex.value,
          activeColor: color,
          onTap: ctrl.goToTab,
        ),
      ),
    );
  }
}

class _NavData {
  final IconData icon;
  final String label;
  const _NavData({required this.icon, required this.label});
}

// ───────────────────────────────────────────────────────────────
// BOTTOM NAV BAR
// ───────────────────────────────────────────────────────────────

class _BottomNavBar extends StatelessWidget {
  final List<_NavData> items;
  final int currentIndex;
  final Color activeColor;
  final ValueChanged<int> onTap;

  const _BottomNavBar({
    required this.items,
    required this.currentIndex,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
        child: Container(
          height: 64.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(100.r),
            boxShadow: [
              BoxShadow(
                color: activeColor.withOpacity(0.15),
                blurRadius: 24,
                offset: const Offset(0, 6),
              ),
            ],
            border: Border.all(
                color: activeColor.withOpacity(0.2), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              items.length, (i) => GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: 20.w, vertical: 8.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[i].icon,
                        size: 22.r,
                        color: currentIndex == i
                            ? activeColor
                            : Colors.grey.shade400,
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        items[i].label,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: currentIndex == i
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: currentIndex == i
                              ? activeColor
                              : Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

