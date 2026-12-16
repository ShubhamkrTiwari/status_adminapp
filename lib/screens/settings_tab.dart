import 'package:flutter/material.dart';
import '../controllers/admin_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/dialogs/send_notification_dialog.dart';

class SettingsTab extends StatefulWidget {
  final AdminController controller;

  const SettingsTab({super.key, required this.controller});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  bool _maintenanceMode = false;
  bool _admobAdsEnabled = true;
  bool _autoApproveUploads = false;
  bool _pushNotificationsEnabled = true;

  final _versionController = TextEditingController(text: 'v2.4.0');
  final _admobIdController = TextEditingController(text: 'ca-app-pub-3907984100085411~1234567890');

  @override
  void dispose() {
    _versionController.dispose();
    _admobIdController.dispose();
    super.dispose();
  }

  void _showNotificationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => SendNotificationDialog(
        onSend: (title, msg, topic) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Notification broadcasted to "$topic"!')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'Settings & App Control',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Manage app configurations, Monetization, Push Notifications, and Maintenance mode.',
            style: TextStyle(color: Colors.grey[500], fontSize: 13),
          ),
          const SizedBox(height: 24),

          // Notification Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.secondaryColor,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 14,
              runSpacing: 14,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.send_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Push Notification Center',
                              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Send custom alerts & status updates directly to all app users.',
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showNotificationDialog(context),
                  icon: const Icon(Icons.notifications_active_rounded, size: 18),
                  label: const Text('Send Alert'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // App Controls Card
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
                const Row(
                  children: [
                    Icon(Icons.tune_rounded, color: AppTheme.primaryColor),
                    SizedBox(width: 8),
                    Text(
                      'Global System Controls',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SwitchListTile(
                  title: const Text('App Maintenance Mode', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: const Text('Temporarily block user app access for server updates.', style: TextStyle(fontSize: 12)),
                  secondary: const Icon(Icons.build_rounded, color: Colors.orange),
                  value: _maintenanceMode,
                  onChanged: (val) => setState(() => _maintenanceMode = val),
                  contentPadding: EdgeInsets.zero,
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('AdMob Monetization Ads', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: const Text('Show Banner, Interstitial & Native ads in user app.', style: TextStyle(fontSize: 12)),
                  secondary: const Icon(Icons.monetization_on_rounded, color: Colors.green),
                  value: _admobAdsEnabled,
                  onChanged: (val) => setState(() => _admobAdsEnabled = val),
                  contentPadding: EdgeInsets.zero,
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Auto-Approve User Uploads', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: const Text('Automatically publish user uploads without moderation queue.', style: TextStyle(fontSize: 12)),
                  secondary: const Icon(Icons.verified_user_rounded, color: Colors.blue),
                  value: _autoApproveUploads,
                  onChanged: (val) => setState(() => _autoApproveUploads = val),
                  contentPadding: EdgeInsets.zero,
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Enable Firebase Cloud Messaging', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: const Text('Allow background push notifications.', style: TextStyle(fontSize: 12)),
                  secondary: const Icon(Icons.notifications_rounded, color: Colors.purple),
                  value: _pushNotificationsEnabled,
                  onChanged: (val) => setState(() => _pushNotificationsEnabled = val),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // App Versions & Admob Config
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
                const Row(
                  children: [
                    Icon(Icons.phonelink_setup_rounded, color: AppTheme.secondaryColor),
                    SizedBox(width: 8),
                    Text(
                      'App Version & API Config',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _versionController,
                  decoration: const InputDecoration(
                    labelText: 'Current Minimum App Version (Force Update)',
                    prefixIcon: Icon(Icons.system_update_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _admobIdController,
                  decoration: const InputDecoration(
                    labelText: 'AdMob App ID',
                    prefixIcon: Icon(Icons.ad_units_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Settings saved successfully!')),
                      );
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Save System Settings'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
