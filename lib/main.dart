/*

// ══════════════════════════════════════════════
//  FULL DEMO APP — run this to preview
// ══════════════════════════════════════════════

import 'package:custom_nav_bar/widgets/custom_navbar.dart';
import 'package:flutter/material.dart';

void main() => runApp(const _DemoApp());

class _DemoApp extends StatelessWidget {
  const _DemoApp();
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF08080D),
      ),
      home: const _DemoHome(),
    );
  }
}

class _DemoHome extends StatefulWidget {
  const _DemoHome();
  @override
  State<_DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<_DemoHome> {
  int _index = 0;

  static const _labels = ['Home', 'Explore', 'Create', 'Alerts', 'Profile'];
  static const _icons = [
    Icons.home_rounded,
    Icons.explore_rounded,
    Icons.add_circle_rounded,
    Icons.notifications_rounded,
    Icons.person_rounded,
  ];

  static const _colors = [
    Color(0xFF6C63FF),
    Color(0xFF3ECFCF),
    Color(0xFFBFA8FF),
    Color(0xFFFF6584),
    Color(0xFF43C6AC),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
            child: child,
          ),
        ),
        child: PageContent(
          key: ValueKey(_index),
          index: _index,
          icon: _icons[_index],
          label: _labels[_index],
          color: _colors[_index],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          NavItem(icon: Icons.home_rounded,              label: 'Home'),
          NavItem(icon: Icons.explore_rounded,           label: 'Explore'),
          NavItem(icon: Icons.add_circle_rounded,        label: 'Create', isAccent: true),
          NavItem(icon: Icons.notifications_rounded,     label: 'Alerts'),
          NavItem(icon: Icons.person_rounded,            label: 'Profile'),
        ],
      ),
    );
  }
}*/
//-------------------------*-----------------------------
/*
import 'package:custom_nav_bar/widgets/custom_navbar2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      // Match your design mockup dimensions
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          home: ShellScreen(),
        );
      },
    );
  }
}*/

// ───────────────────────────────────────────────────────────────
// 9.  APP ENTRY
// ───────────────────────────────────────────────────────────────

import 'package:custom_nav_bar/views/role_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';

// ───────────────────────────────────────────────────────────────
// ENTRY
// ───────────────────────────────────────────────────────────────

void main() {
  runApp(const NavApp());
}

class NavApp extends StatelessWidget {
  const NavApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      builder: (_,_) => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        home: const RolePickerScreen(),
      ),
    );
  }
}

