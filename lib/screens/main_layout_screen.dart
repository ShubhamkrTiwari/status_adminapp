import 'package:flutter/material.dart';
import '../widgets/motion_bottom_nav_bar.dart';
import '../controllers/admin_controller.dart';
import '../theme/app_theme.dart';
import 'dashboard_tab.dart';
import 'status_management_tab.dart';
import 'users_tab.dart';
import 'competitions_tab.dart';
import 'categories_tab.dart';
import 'moderation_tab.dart';
import 'settings_tab.dart';
import '../widgets/dialogs/upload_status_dialog.dart';

class MainLayoutScreen extends StatelessWidget {
  final AdminController controller;

  const MainLayoutScreen({super.key, required this.controller});

  void _showUploadDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => UploadStatusDialog(
        categories: controller.categories,
        onAdd: (item) {
          controller.addStatus(item);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Status uploaded successfully!')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width >= 900;

    final List<Widget> tabs = [
      DashboardTab(controller: controller),
      StatusManagementTab(controller: controller),
      UsersTab(controller: controller),
      CompetitionsTab(controller: controller),
      CategoriesTab(controller: controller),
      ModerationTab(controller: controller),
      SettingsTab(controller: controller),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.video_library_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'CRAFTUS ADMIN',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 0.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'CraftUs / Caratone Tech',
                    style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Theme Toggle Button
          IconButton(
            icon: Icon(
              controller.isDarkMode ? Icons.wb_sunny_rounded : Icons.nightlight_round,
              color: controller.isDarkMode ? Colors.amber : AppTheme.primaryColor,
            ),
            tooltip: 'Toggle Theme',
            onPressed: () => controller.toggleTheme(),
          ),
          const SizedBox(width: 4),

          // Moderation Notification Badge
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_rounded),
                onPressed: () => controller.setTabIndex(5),
                tooltip: 'Moderation Queue',
              ),
              if (controller.pendingStatuses.isNotEmpty)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${controller.pendingStatuses.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),

          // Quick Upload Button
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: ElevatedButton.icon(
              onPressed: () => _showUploadDialog(context),
              icon: const Icon(Icons.cloud_upload_rounded, size: 18),
              label: Text(isWide ? 'Upload Status' : 'Upload'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Profile Avatar
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
              child: const Icon(Icons.person_rounded, color: AppTheme.primaryColor, size: 22),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          // NavigationRail for Desktop / Wide screens
          if (isWide)
            NavigationRail(
              selectedIndex: controller.selectedTabIndex.clamp(0, tabs.length - 1),
              onDestinationSelected: (index) => controller.setTabIndex(index),
              labelType: NavigationRailLabelType.all,
              backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              selectedIconTheme: const IconThemeData(color: AppTheme.primaryColor),
              useIndicator: true,
              indicatorColor: AppTheme.primaryColor.withValues(alpha: 0.15),
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: Text('Dashboard'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.video_collection_outlined),
                  selectedIcon: Icon(Icons.video_collection_rounded),
                  label: Text('Statuses'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.people_outline_rounded),
                  selectedIcon: Icon(Icons.people_rounded),
                  label: Text('Users & Logins'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.leaderboard_outlined),
                  selectedIcon: Icon(Icons.leaderboard_rounded),
                  label: Text('Contests'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.category_outlined),
                  selectedIcon: Icon(Icons.category_rounded),
                  label: Text('Categories'),
                ),
                NavigationRailDestination(
                  icon: Badge(
                    label: Text('${controller.pendingStatuses.length}'),
                    isLabelVisible: controller.pendingStatuses.isNotEmpty,
                    child: const Icon(Icons.fact_check_outlined),
                  ),
                  selectedIcon: Badge(
                    label: Text('${controller.pendingStatuses.length}'),
                    isLabelVisible: controller.pendingStatuses.isNotEmpty,
                    child: const Icon(Icons.fact_check_rounded),
                  ),
                  label: const Text('Moderation'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings_rounded),
                  label: Text('Settings'),
                ),
              ],
            ),

          // Divider if Wide screen
          if (isWide) VerticalDivider(thickness: 1, width: 1, color: isDark ? Colors.white10 : Colors.black12),

          // Main Tab Body
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: tabs[controller.selectedTabIndex.clamp(0, tabs.length - 1)],
            ),
          ),
        ],
      ),

      // Motion Animated Bottom Navigation Bar for Mobile screens
      bottomNavigationBar: isWide
          ? null
          : MotionBottomNavBar(
              selectedIndex: controller.selectedTabIndex.clamp(0, tabs.length - 1),
              onTabSelected: (index) => controller.setTabIndex(index),
              items: [
                const MotionNavItem(
                  icon: Icons.dashboard_outlined,
                  activeIcon: Icons.dashboard_rounded,
                  label: 'Home',
                ),
                const MotionNavItem(
                  icon: Icons.video_collection_outlined,
                  activeIcon: Icons.video_collection_rounded,
                  label: 'Status',
                ),
                const MotionNavItem(
                  icon: Icons.people_outline_rounded,
                  activeIcon: Icons.people_rounded,
                  label: 'Users',
                ),
                const MotionNavItem(
                  icon: Icons.leaderboard_outlined,
                  activeIcon: Icons.leaderboard_rounded,
                  label: 'Rank',
                ),
                const MotionNavItem(
                  icon: Icons.category_outlined,
                  activeIcon: Icons.category_rounded,
                  label: 'Tag',
                ),
                MotionNavItem(
                  icon: Icons.fact_check_outlined,
                  activeIcon: Icons.fact_check_rounded,
                  label: 'Review',
                  badgeCount: controller.pendingStatuses.length,
                ),
                const MotionNavItem(
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings_rounded,
                  label: 'Config',
                ),
              ],
            ),
    );
  }
}
