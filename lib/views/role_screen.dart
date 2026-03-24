import 'package:custom_nav_bar/widgets/BottomNavBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

// ───────────────────────────────────────────────────────────────
// ROLE PICKER SCREEN
// ───────────────────────────────────────────────────────────────

class RolePickerScreen extends StatelessWidget {
  const RolePickerScreen({super.key});

  void _enter(UserRole role) {
    Get.off(() => ShellScreen(role: role));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 28.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 64.h),
              Text('Welcome 👋',
                  style: TextStyle(
                      fontSize: 32.sp, fontWeight: FontWeight.w800)),
              SizedBox(height: 8.h),
              Text('Choose your role to continue',
                  style: TextStyle(
                      fontSize: 15.sp, color: Colors.grey.shade500)),
              SizedBox(height: 56.h),

              // Admin card
              _RoleCard(
                title: 'Admin',
                subtitle: 'Manage users, content & settings',
                icon: Icons.shield_rounded,
                color: const Color(0xFF5C6BC0),
                onTap: () => _enter(UserRole.admin),
              ),
              SizedBox(height: 16.h),

              // User card
              _RoleCard(
                title: 'User',
                subtitle: 'Browse content & manage profile',
                icon: Icons.person_rounded,
                color: const Color(0xFF26A69A),
                onTap: () => _enter(UserRole.user),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.12),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52.r,
              height: 52.r,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Icon(icon, color: color, size: 26.r),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w700)),
                  SizedBox(height: 3.h),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 13.sp,
                          color: Colors.grey.shade500)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 16.r, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}