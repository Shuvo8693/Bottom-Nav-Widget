import 'package:custom_nav_bar/views/role_screen.dart';
import 'package:custom_nav_bar/widgets/BottomNavBar.dart';
import 'package:custom_nav_bar/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

// ───────────────────────────────────────────────────────────────
// HOME SCREEN  — different UI per role
// ───────────────────────────────────────────────────────────────

class HomeScreen extends StatelessWidget {
  final UserRole role;
  const HomeScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == UserRole.admin;
    final color   = isAdmin ? const Color(0xFF5C6BC0) : const Color(0xFF26A69A);
    final name    = isAdmin ? 'Admin' : 'User';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 22.r,
                    backgroundColor: color.withOpacity(0.12),
                    child: Icon(
                        isAdmin
                            ? Icons.shield_rounded
                            : Icons.person_rounded,
                        color: color,
                        size: 22.r),
                  ),
                  SizedBox(width: 12.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hello, $name 👋',
                          style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700)),
                      Text(
                          isAdmin
                              ? 'Manage your dashboard'
                              : 'Welcome back!',
                          style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey.shade500)),
                    ],
                  ),
                  const Spacer(),
                  _switchRoleButton(),
                ],
              ),
              SizedBox(height: 24.h),

              // Stats row — admin sees extra card
              if (isAdmin) ...[
                Row(
                  children: [
                    StatCard(
                        label: 'Total Users',
                        value: '1,284',
                        icon: Icons.group_rounded,
                        color: color),
                    SizedBox(width: 12.w),
                    StatCard(
                        label: 'Active',
                        value: '942',
                        icon: Icons.bolt_rounded,
                        color: Colors.orange),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    StatCard(
                        label: 'Reports',
                        value: '37',
                        icon: Icons.bar_chart_rounded,
                        color: Colors.pinkAccent),
                    SizedBox(width: 12.w),
                    StatCard(
                        label: 'Revenue',
                        value: '\$8.2k',
                        icon: Icons.attach_money_rounded,
                        color: Colors.green),
                  ],
                ),
              ] else ...[
                Row(
                  children: [
                    StatCard(
                        label: 'My Orders',
                        value: '12',
                        icon: Icons.shopping_bag_rounded,
                        color: color),
                    SizedBox(width: 12.w),
                    StatCard(
                        label: 'Saved',
                        value: '5',
                        icon: Icons.bookmark_rounded,
                        color: Colors.orange),
                  ],
                ),
              ],

              SizedBox(height: 24.h),

              // Recent section
              Text(
                  isAdmin ? 'Recent Reports' : 'Recent Activity',
                  style: TextStyle(
                      fontSize: 16.sp, fontWeight: FontWeight.w700)),
              SizedBox(height: 12.h),
              ...List.generate(
                  4,
                      (i) => ListTileCard(
                    title: isAdmin
                        ? 'Report #${1020 + i}'
                        : 'Order #${5510 + i}',
                    subtitle: isAdmin
                        ? 'Submitted ${i + 1}h ago'
                        : 'Delivered ${i + 1} day ago',
                    icon: isAdmin
                        ? Icons.description_rounded
                        : Icons.shopping_bag_outlined,
                    color: color,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _switchRoleButton() {
    return GestureDetector(
      onTap: () => Get.offAll(() => const RolePickerScreen()),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text('Switch Role',
            style: TextStyle(
                fontSize: 11.sp, color: Colors.grey.shade600)),
      ),
    );
  }
}

