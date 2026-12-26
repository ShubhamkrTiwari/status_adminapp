import 'package:flutter/material.dart';
import '../controllers/admin_controller.dart';
import '../models/status_models.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_card.dart';
import '../widgets/dialogs/upload_status_dialog.dart';
import '../widgets/dialogs/add_category_dialog.dart';
import '../widgets/dialogs/send_notification_dialog.dart';

class DashboardTab extends StatelessWidget {
  final AdminController controller;

  const DashboardTab({super.key, required this.controller});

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

  void _showAddCategoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AddCategoryDialog(
        onAdd: (cat) {
          controller.addCategory(cat);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Category created successfully!')),
          );
        },
      ),
    );
  }

  void _showNotificationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => SendNotificationDialog(
        onSend: (title, msg, topic) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Notification sent to "$topic"!')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = controller.stats;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final videoCount = controller.statuses.where((s) => s.type == StatusType.video).length;
    final imageCount = controller.statuses.where((s) => s.type == StatusType.image).length;
    final quoteCount = controller.statuses.where((s) => s.type == StatusType.quote).length;
    final totalCount = controller.statuses.isNotEmpty ? controller.statuses.length : 1;

    return RefreshIndicator(
      color: AppTheme.primaryColor,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      onRefresh: () async {
        await controller.fetchLiveStats();
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner / Welcome
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.purpleAccent,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 16,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '⚡ Admin Overview',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Welcome Back, Admin! 👋',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'CraftUs live server stats synced. You have ${controller.pendingStatuses.length} pending status approvals.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showUploadDialog(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New Status'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Stat Cards Section (All 8 Live Metrics)
          const Text(
            'Performance Metrics & Quick Controls',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),

          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 1000 ? 2 : 1;
              final childAspectRatio = constraints.maxWidth > 1000
                  ? 3.6
                  : (constraints.maxWidth > 600 ? 4.2 : 3.2);

              return GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: childAspectRatio,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  StatCard(
                    title: 'Total Users',
                    value: '${stats.totalUsers}',
                    trendText: 'Registered members',
                    isPositive: true,
                    icon: Icons.people_alt_rounded,
                    color: const Color(0xFF6366F1),
                    progress: 0.85,
                    onTap: () => controller.setTabIndex(2), // Users tab
                  ),
                  StatCard(
                    title: 'Verified Users',
                    value: '${stats.verifiedUsers}',
                    trendText: 'Verified profiles',
                    isPositive: true,
                    icon: Icons.verified_rounded,
                    color: const Color(0xFF3B82F6),
                    progress: 0.78,
                    onTap: () => controller.setTabIndex(2),
                  ),
                  StatCard(
                    title: 'Premium Members',
                    value: '${stats.premiumUsers}',
                    trendText: 'Paid paywall active',
                    isPositive: true,
                    icon: Icons.workspace_premium_rounded,
                    color: const Color(0xFFEAB308),
                    progress: 0.65,
                    onTap: () => controller.setTabIndex(2),
                  ),
                  StatCard(
                    title: 'Blocked Users',
                    value: '${stats.blockedUsers}',
                    trendText: 'Moderated accounts',
                    isPositive: stats.blockedUsers == 0,
                    icon: Icons.block_rounded,
                    color: const Color(0xFFEF4444),
                    progress: 0.15,
                    onTap: () => controller.setTabIndex(2),
                  ),
                  StatCard(
                    title: 'Total Login Events',
                    value: '${stats.totalLogins}',
                    trendText: 'Authentication events',
                    isPositive: true,
                    icon: Icons.login_rounded,
                    color: const Color(0xFF10B981),
                    progress: 0.92,
                    onTap: () => controller.setTabIndex(2),
                  ),
                  StatCard(
                    title: 'Total Templates',
                    value: '${stats.totalTemplates}',
                    trendText: 'Active Media Statuses',
                    isPositive: true,
                    icon: Icons.video_collection_rounded,
                    color: const Color(0xFF8B5CF6),
                    progress: 0.90,
                    onTap: () => controller.setTabIndex(1),
                  ),
                  StatCard(
                    title: 'Total Likes & Favorites',
                    value: '${stats.totalLikes}',
                    trendText: 'User engagement',
                    isPositive: true,
                    icon: Icons.favorite_rounded,
                    color: const Color(0xFFEC4899),
                    progress: 0.88,
                  ),
                  StatCard(
                    title: 'Active Competitions',
                    value: '${stats.totalCompetitions}',
                    trendText: 'Video contests',
                    isPositive: true,
                    icon: Icons.emoji_events_rounded,
                    color: const Color(0xFFF97316),
                    progress: 0.50,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 28),

          // Quick Action Shortcuts
          const Text(
            'Quick Action Menu',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),

          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 650) {
                return Column(
                  children: [
                    _buildQuickActionMenuTile(
                      context,
                      title: 'Upload New Status',
                      subtitle: 'Add video, image, or quote status',
                      icon: Icons.cloud_upload_rounded,
                      color: const Color(0xFF6366F1),
                      onTap: () => _showUploadDialog(context),
                    ),
                    const SizedBox(height: 10),
                    _buildQuickActionMenuTile(
                      context,
                      title: 'Add Category Tag',
                      subtitle: 'Create status classification',
                      icon: Icons.category_rounded,
                      color: const Color(0xFFEC4899),
                      onTap: () => _showAddCategoryDialog(context),
                    ),
                    const SizedBox(height: 10),
                    _buildQuickActionMenuTile(
                      context,
                      title: 'Broadcast Push Notice',
                      subtitle: 'Send instant notification alert',
                      icon: Icons.notifications_active_rounded,
                      color: const Color(0xFF10B981),
                      onTap: () => _showNotificationDialog(context),
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(
                    child: _buildQuickActionMenuTile(
                      context,
                      title: 'Upload New Status',
                      subtitle: 'Add video, image, or quote',
                      icon: Icons.cloud_upload_rounded,
                      color: const Color(0xFF6366F1),
                      onTap: () => _showUploadDialog(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickActionMenuTile(
                      context,
                      title: 'Add Category Tag',
                      subtitle: 'Create status category',
                      icon: Icons.category_rounded,
                      color: const Color(0xFFEC4899),
                      onTap: () => _showAddCategoryDialog(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickActionMenuTile(
                      context,
                      title: 'Broadcast Push Notice',
                      subtitle: 'Send notification alert',
                      icon: Icons.notifications_active_rounded,
                      color: const Color(0xFF10B981),
                      onTap: () => _showNotificationDialog(context),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 28),

          // Media Distribution Breakdown
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.grey.withValues(alpha: 0.12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Content Format Breakdown',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildFormatBar(
                  label: 'Video Statuses',
                  count: videoCount,
                  total: totalCount,
                  color: const Color(0xFFEC4899),
                  icon: Icons.videocam_rounded,
                ),
                const SizedBox(height: 12),
                _buildFormatBar(
                  label: 'Image Statuses',
                  count: imageCount,
                  total: totalCount,
                  color: const Color(0xFF0EA5E9),
                  icon: Icons.image_rounded,
                ),
                const SizedBox(height: 12),
                _buildFormatBar(
                  label: 'Quote / Shayari Statuses',
                  count: quoteCount,
                  total: totalCount,
                  color: const Color(0xFF8B5CF6),
                  icon: Icons.format_quote_rounded,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Trending Statuses Preview Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Row(
                  children: [
                    Icon(Icons.whatshot_rounded, color: Colors.orange, size: 20),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Trending Statuses Now',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  controller.setTabIndex(1);
                  controller.toggleTrendingFilter();
                },
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Trending Statuses Preview
          LayoutBuilder(
            builder: (context, constraints) {
              final trendingList = controller.statuses.where((s) => s.isTrending).toList();

              if (trendingList.isEmpty) {
                return const Text('No trending statuses set yet.');
              }

              final crossCount = constraints.maxWidth > 900
                  ? 3
                  : (constraints.maxWidth > 550 ? 2 : 1);
              final aspect = constraints.maxWidth > 900
                  ? 0.8
                  : (constraints.maxWidth > 550 ? 0.75 : 1.1);

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossCount,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: aspect,
                ),
                itemCount: trendingList.take(3).length,
                itemBuilder: (context, i) {
                  final status = trendingList[i];
                  return StatusCard(
                    status: status,
                    onDelete: () => controller.deleteStatus(status.id),
                    onToggleTrending: () => controller.toggleTrending(status.id),
                    onToggleFeatured: () => controller.toggleFeatured(status.id),
                  );
                },
              );
            },
          ),
        ],
      ),
    ),
  );
}

  Widget _buildQuickActionMenuTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withValues(alpha: 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.75)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey[600]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: isDark ? Colors.grey[500] : Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormatBar({
    required String label,
    required int count,
    required int total,
    required Color color,
    required IconData icon,
  }) {
    final double percent = (count / total).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$count items (${(percent * 100).toStringAsFixed(0)}%)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: percent,
            minHeight: 8,
            backgroundColor: color.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
