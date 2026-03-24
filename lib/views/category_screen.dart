import 'package:custom_nav_bar/controller/shell_controller.dart';
import 'package:custom_nav_bar/widgets/BottomNavBar.dart';
import 'package:custom_nav_bar/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


// ───────────────────────────────────────────────────────────────
// CATEGORY SCREEN — different content per role
// ───────────────────────────────────────────────────────────────

class CategoryScreen extends StatelessWidget {
  final UserRole role;
  const CategoryScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == UserRole.admin;
    final color   = isAdmin ? const Color(0xFF5C6BC0) : const Color(0xFF26A69A);

    final List<Map<String, dynamic>> categories = isAdmin
        ? [
      {'label': 'Users',    'icon': Icons.group_rounded,       'count': '1.2k'},
      {'label': 'Content',  'icon': Icons.article_rounded,     'count': '340'},
      {'label': 'Settings', 'icon': Icons.settings_rounded,    'count': '12'},
      {'label': 'Reports',  'icon': Icons.bar_chart_rounded,   'count': '87'},
      {'label': 'Billing',  'icon': Icons.credit_card_rounded, 'count': '5'},
      {'label': 'Logs',     'icon': Icons.history_rounded,     'count': '2k'},
    ]
        : [
      {'label': 'Fashion',     'icon': Icons.checkroom_rounded,       'count': '220'},
      {'label': 'Electronics', 'icon': Icons.devices_rounded,         'count': '180'},
      {'label': 'Books',       'icon': Icons.menu_book_rounded,       'count': '95'},
      {'label': 'Sports',      'icon': Icons.sports_soccer_rounded,   'count': '60'},
      {'label': 'Food',        'icon': Icons.restaurant_rounded,      'count': '140'},
      {'label': 'Travel',      'icon': Icons.flight_rounded,          'count': '33'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FB),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isAdmin ? 'Manage' : 'Categories',
                  style: TextStyle(
                      fontSize: 26.sp, fontWeight: FontWeight.w800)),
              SizedBox(height: 4.h),
              Text(
                  isAdmin
                      ? 'Admin control panel sections'
                      : 'Browse by category',
                  style: TextStyle(
                      fontSize: 13.sp, color: Colors.grey.shade500)),
              SizedBox(height: 24.h),
              Expanded(
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 12.h,
                    childAspectRatio: 1.3,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (_, i) => CategoryCard(
                    label: categories[i]['label'],
                    icon: categories[i]['icon'],
                    count: categories[i]['count'],
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}