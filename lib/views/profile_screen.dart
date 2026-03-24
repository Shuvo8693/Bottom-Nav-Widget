import 'package:custom_nav_bar/views/role_screen.dart';
import 'package:custom_nav_bar/widgets/BottomNavBar.dart';
import 'package:custom_nav_bar/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controller/shell_controller.dart';

// ───────────────────────────────────────────────────────────────
// PROFILE SCREEN — same for both roles, shows role badge
// ───────────────────────────────────────────────────────────────

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl    = Get.find<ShellController>();
    final isAdmin = ctrl.role.value == UserRole.admin;
    final color   = isAdmin ? const Color(0xFF5C6BC0) : const Color(0xFF26A69A);
    final label   = isAdmin ? 'Admin' : 'User';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.r),
          child: Column(
            children: [
              SizedBox(height: 20.h),
              // Avatar
              CircleAvatar(
                radius: 46.r,
                backgroundColor: color.withOpacity(0.12),
                child: Icon(
                    isAdmin
                        ? Icons.shield_rounded
                        : Icons.person_rounded,
                    size: 44.r,
                    color: color),
              ),
              SizedBox(height: 12.h),
              Text('John Doe',
                  style: TextStyle(
                      fontSize: 20.sp, fontWeight: FontWeight.w700)),
              SizedBox(height: 4.h),
              // Role badge
              Container(
                padding: EdgeInsets.symmetric(
                    horizontal: 14.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(label,
                    style: TextStyle(
                        fontSize: 12.sp,
                        color: color,
                        fontWeight: FontWeight.w600)),
              ),
              SizedBox(height: 28.h),

              // Info tiles
              InfoTile(icon: Icons.email_rounded,
                  label: 'Email', value: 'john@example.com'),
              InfoTile(icon: Icons.phone_rounded,
                  label: 'Phone', value: '+880 1234 567890'),
              InfoTile(icon: Icons.location_on_rounded,
                  label: 'Location', value: 'Dhaka, Bangladesh'),

              if (isAdmin)
                InfoTile(icon: Icons.admin_panel_settings_rounded,
                    label: 'Access Level', value: 'Full Access'),

              SizedBox(height: 24.h),

              // Logout
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r)),
                  ),
                  icon: const Icon(Icons.logout_rounded,
                      color: Colors.white),
                  label: Text('Switch Role',
                      style: TextStyle(
                          fontSize: 15.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600)),
                  onPressed: () =>
                      Get.offAll(() => const RolePickerScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}