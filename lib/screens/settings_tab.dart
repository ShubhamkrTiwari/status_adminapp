import 'package:flutter/material.dart';
import '../controllers/admin_controller.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/dialogs/send_notification_dialog.dart';

class SettingsTab extends StatefulWidget {
  final AdminController controller;

  const SettingsTab({super.key, required this.controller});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  // App Maintenance Mode (PATCH /api/admin/maintenance)
  bool _maintenanceMode = false;
  bool _loadingMaintenance = false;
  bool _savingMaintenance = false;
  final _maintenanceTitleController = TextEditingController(text: 'Under Maintenance');
  final _maintenanceMessageController = TextEditingController(text: 'Server update chal raha hai, thodi der baad try karein.');

  bool _admobAdsEnabled = true;
  bool _autoApproveUploads = false;
  bool _pushNotificationsEnabled = true;

  // Subscription Mode Toggles & Price Inputs (Live Admin API)
  bool _monthlySubActive = false;
  bool _weeklySubActive = false;
  bool _loadingSubs = false;

  final _monthlyPriceController = TextEditingController(text: '99');
  final _weeklyPriceController = TextEditingController(text: '49');

  // Live Subscribers & Revenue Analytics State (GET /api/admin/subscribers)
  List<dynamic> _subscribersList = [];
  Map<String, dynamic> _subscribersSummary = {
    'totalSubscribers': 0,
    'activeSubscribers': 0,
    'totalRevenue': 0,
  };
  bool _loadingSubscribers = false;
  String _subscriberStatusFilter = '';

  // Live Push Notifications State (GET /api/admin/notifications)
  bool _pushConfigured = true;
  int _registeredDevicesCount = 0;
  List<dynamic> _notificationsHistory = [];
  bool _loadingNotifications = false;

  // Live App Update Config (PATCH /api/admin/app-update)
  bool _appUpdateEnabled = false;
  bool _forceUpdateEnabled = false;
  bool _loadingAppUpdate = false;
  bool _savingAppUpdate = false;

  final _versionController = TextEditingController(text: '1.2.0');
  final _buildNumberController = TextEditingController(text: '12');
  final _updateTitleController = TextEditingController(text: 'New Update Available');
  final _updateMessageController = TextEditingController(text: 'Please update CraftUs to the latest version.');
  final _androidUrlController = TextEditingController(text: 'https://play.google.com/store/apps/details?id=com.example.app');
  final _iosUrlController = TextEditingController(text: 'https://apps.apple.com/app/id123456789');

  final _admobIdController = TextEditingController(text: 'ca-app-pub-3907984100085411~1234567890');

  @override
  void initState() {
    super.initState();
    _fetchSubscriptionState();
    _fetchSubscribers();
    _fetchNotificationStats();
    _fetchAppUpdateConfig();
    _fetchMaintenanceStatus();
  }

  Future<void> _fetchMaintenanceStatus() async {
    if (ApiService.isAuthenticated) {
      setState(() => _loadingMaintenance = true);
      final res = await ApiService.getMaintenanceMode();
      if (mounted && res['success'] == true && res['data'] != null) {
        final data = res['data'];
        final Map<String, dynamic> mData = (data['maintenance'] is Map)
            ? Map<String, dynamic>.from(data['maintenance'])
            : (data is Map<String, dynamic> ? data : {});

        if (mData.isNotEmpty) {
          setState(() {
            _maintenanceMode = mData['isEnabled'] ?? false;
            if (mData['title'] != null) _maintenanceTitleController.text = mData['title'].toString();
            if (mData['message'] != null) _maintenanceMessageController.text = mData['message'].toString();
          });
        }
      }
      if (mounted) setState(() => _loadingMaintenance = false);
    }
  }

  Future<void> _saveMaintenanceMode(bool value) async {
    setState(() {
      _maintenanceMode = value;
      _savingMaintenance = true;
    });

    final payload = {
      'isEnabled': value,
      'title': _maintenanceTitleController.text.trim(),
      'message': _maintenanceMessageController.text.trim(),
    };

    if (ApiService.isAuthenticated) {
      final res = await ApiService.updateMaintenanceMode(payload);
      if (mounted) {
        setState(() => _savingMaintenance = false);
        if (res['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: value ? Colors.orange : Colors.green,
              content: Text(
                value
                    ? '⚡ App Maintenance Mode is ON! User App access is now blocked.'
                    : '⚡ App Maintenance Mode is OFF! User App is live for all.',
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(backgroundColor: Colors.red, content: Text('Error: ${res['error']}')),
          );
        }
      }
    } else {
      if (mounted) setState(() => _savingMaintenance = false);
    }
  }

  Future<void> _fetchSubscriptionState() async {
    if (ApiService.isAuthenticated) {
      setState(() => _loadingSubs = true);
      final res = await ApiService.getAdminSubscriptions();
      if (mounted && res['success'] == true && res['data'] != null) {
        final data = res['data'];
        final List plans = (data is List) ? data : (data['plans'] ?? data['data'] ?? []);

        bool hasMonthly = false;
        bool hasWeekly = false;

        for (var p in plans) {
          if (p is Map) {
            final id = p['_id']?.toString().toLowerCase() ?? p['id']?.toString().toLowerCase() ?? '';
            final type = p['type']?.toString().toLowerCase() ?? id;
            final active = p['isActive'] ?? false;
            final price = p['price'];

            if (type.contains('monthly') || id.contains('monthly')) {
              hasMonthly = active;
              if (price != null) {
                _monthlyPriceController.text = price.toString();
              }
            }
            if (type.contains('weekly') || id.contains('weekly')) {
              hasWeekly = active;
              if (price != null) {
                _weeklyPriceController.text = price.toString();
              }
            }
          }
        }

        setState(() {
          _monthlySubActive = hasMonthly;
          _weeklySubActive = hasWeekly;
          _loadingSubs = false;
        });
      } else {
        if (mounted) setState(() => _loadingSubs = false);
      }
    }
  }

  Future<void> _fetchSubscribers() async {
    if (ApiService.isAuthenticated) {
      setState(() => _loadingSubscribers = true);
      final res = await ApiService.getSubscribers(
        status: _subscriberStatusFilter,
        limit: 20,
      );

      if (mounted) {
        if (res['success'] == true && res['data'] != null) {
          final data = res['data'];
          setState(() {
            _subscribersSummary = data['summary'] is Map<String, dynamic>
                ? data['summary']
                : (data['summary'] is Map ? Map<String, dynamic>.from(data['summary']) : _subscribersSummary);
            _subscribersList = (data['subscribers'] is List) ? data['subscribers'] : [];
            _loadingSubscribers = false;
          });
        } else {
          setState(() => _loadingSubscribers = false);
        }
      }
    }
  }

  Future<void> _fetchNotificationStats() async {
    if (ApiService.isAuthenticated) {
      setState(() => _loadingNotifications = true);
      final res = await ApiService.fetchAdminNotifications(limit: 20);

      if (mounted) {
        if (res['success'] == true && res['data'] != null) {
          final data = res['data'];
          setState(() {
            _pushConfigured = data['pushConfigured'] ?? true;
            _registeredDevicesCount = data['registeredDevicesCount'] ?? 0;
            _notificationsHistory = (data['notifications'] is List) ? data['notifications'] : [];
            _loadingNotifications = false;
          });
        } else {
          setState(() => _loadingNotifications = false);
        }
      }
    }
  }

  Future<void> _fetchAppUpdateConfig() async {
    if (ApiService.isAuthenticated) {
      setState(() => _loadingAppUpdate = true);
      final res = await ApiService.getAppUpdateConfig();
      if (mounted && res['success'] == true && res['data'] != null) {
        final data = res['data'];
        final Map<String, dynamic> config = (data['config'] is Map) ? data['config'] : (data is Map<String, dynamic> ? data : {});

        if (config.isNotEmpty) {
          setState(() {
            _appUpdateEnabled = config['isEnabled'] ?? false;
            _forceUpdateEnabled = config['forceUpdate'] ?? false;
            if (config['latestVersion'] != null) _versionController.text = config['latestVersion'].toString();
            if (config['latestBuildNumber'] != null) _buildNumberController.text = config['latestBuildNumber'].toString();
            if (config['title'] != null) _updateTitleController.text = config['title'].toString();
            if (config['message'] != null) _updateMessageController.text = config['message'].toString();
            if (config['androidUrl'] != null) _androidUrlController.text = config['androidUrl'].toString();
            if (config['iosUrl'] != null) _iosUrlController.text = config['iosUrl'].toString();
          });
        }
      }
      if (mounted) setState(() => _loadingAppUpdate = false);
    }
  }

  Future<void> _saveAppUpdateConfig() async {
    setState(() => _savingAppUpdate = true);

    final buildNum = int.tryParse(_buildNumberController.text.trim()) ?? 1;

    final configPayload = {
      'isEnabled': _appUpdateEnabled,
      'forceUpdate': _forceUpdateEnabled,
      'latestVersion': _versionController.text.trim(),
      'latestBuildNumber': buildNum,
      'title': _updateTitleController.text.trim(),
      'message': _updateMessageController.text.trim(),
      'androidUrl': _androidUrlController.text.trim(),
      'iosUrl': _iosUrlController.text.trim(),
    };

    if (ApiService.isAuthenticated) {
      final res = await ApiService.updateAppUpdateConfig(configPayload);
      if (mounted) {
        setState(() => _savingAppUpdate = false);
        if (res['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: _appUpdateEnabled ? Colors.green : Colors.orange,
              content: Text(
                _appUpdateEnabled
                    ? '⚡ App Update Broadcasted! (Force Update: ${_forceUpdateEnabled ? "YES" : "NO"})'
                    : '⚡ App Update Prompt is OFF for users.',
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text('Failed to update app config: ${res['error']}'),
            ),
          );
        }
      }
    } else {
      if (mounted) {
        setState(() => _savingAppUpdate = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved locally.')),
        );
      }
    }
  }

  Future<void> _updateSubscriptionPlan(String planType, bool isActive) async {
    final priceNum = num.tryParse(planType == 'monthly' ? _monthlyPriceController.text.trim() : _weeklyPriceController.text.trim());

    setState(() {
      if (planType == 'monthly') _monthlySubActive = isActive;
      if (planType == 'weekly') _weeklySubActive = isActive;
    });

    if (ApiService.isAuthenticated) {
      final res = await ApiService.updateAdminSubscription(
        planType,
        isActive: isActive,
        price: priceNum,
      );

      if (mounted) {
        if (res['success'] == true) {
          final isFree = !_monthlySubActive && !_weeklySubActive;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: isFree ? Colors.orange : Colors.green,
              content: Text(
                isFree
                    ? '⚡ Subscription plan $planType set to OFF (FREE MODE).'
                    : '⚡ Subscription plan $planType set to ON (Price: ₹/\$$priceNum)!',
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text('Failed to update subscription: ${res['error']}'),
            ),
          );
        }
      }
    }
  }

  void _showEditSubscriberDialog(Map<String, dynamic> subscriber) {
    final String id = subscriber['_id'] ?? subscriber['id'] ?? '';
    final String name = subscriber['displayName'] ?? subscriber['email'] ?? 'User';
    String status = subscriber['status'] ?? 'active';
    final notesController = TextEditingController(text: subscriber['notes'] ?? '');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Edit Subscriber: $name', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Subscription Status', prefixIcon: Icon(Icons.verified_rounded)),
                    items: const [
                      DropdownMenuItem(value: 'active', child: Text('Active (Premium ON)', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
                      DropdownMenuItem(value: 'expired', child: Text('Expired', style: TextStyle(color: Colors.orange))),
                      DropdownMenuItem(value: 'cancelled', child: Text('Cancelled (Premium OFF)', style: TextStyle(color: Colors.red))),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => status = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Admin Notes', prefixIcon: Icon(Icons.note_alt_rounded)),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: () async {
                  final nav = Navigator.of(ctx);
                  final res = await ApiService.deleteSubscriber(id);
                  if (mounted) {
                    nav.pop();
                    if (res['success'] == true) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Subscriber record deleted!')));
                      _fetchSubscribers();
                    }
                  }
                },
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18),
                label: const Text('Delete Record', style: TextStyle(color: Colors.red)),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  final nav = Navigator.of(ctx);
                  final res = await ApiService.updateSubscriber(id, {
                    'status': status,
                    'notes': notesController.text.trim(),
                  });
                  if (mounted) {
                    nav.pop();
                    if (res['success'] == true) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('⚡ Subscriber updated & user isPremium synced!')));
                      _fetchSubscribers();
                    }
                  }
                },
                icon: const Icon(Icons.save_rounded, size: 18),
                label: const Text('Save Changes'),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _maintenanceTitleController.dispose();
    _maintenanceMessageController.dispose();
    _monthlyPriceController.dispose();
    _weeklyPriceController.dispose();
    _versionController.dispose();
    _buildNumberController.dispose();
    _updateTitleController.dispose();
    _updateMessageController.dispose();
    _androidUrlController.dispose();
    _iosUrlController.dispose();
    _admobIdController.dispose();
    super.dispose();
  }

  void _showNotificationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => SendNotificationDialog(
        onSend: (title, msg, topic) {
          _fetchNotificationStats();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isAppFreeMode = !_monthlySubActive && !_weeklySubActive;

    return RefreshIndicator(
      color: AppTheme.primaryColor,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      onRefresh: () async {
        await _fetchSubscriptionState();
        await _fetchSubscribers();
        await _fetchNotificationStats();
        await _fetchAppUpdateConfig();
        await _fetchMaintenanceStatus();
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Text(
              'Settings & Monetization Control',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Manage app configurations, Monetization, Revenue Analytics, App Force Update, Push Notifications, and Maintenance mode.',
              style: TextStyle(color: Colors.grey[500], fontSize: 13),
            ),
            const SizedBox(height: 24),

            // LIVE SUBSCRIPTIONS & PRICING CONTROL CARD
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isAppFreeMode
                      ? [const Color(0xFFF97316), const Color(0xFFEA580C)] // Amber Orange Free Mode
                      : [const Color(0xFF10B981), const Color(0xFF059669)], // Emerald Green Subscription Mode
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: (isAppFreeMode ? Colors.orange : Colors.green).withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Banner inside Card (100% Overflow Proof with Expanded)
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isAppFreeMode ? Icons.card_giftcard_rounded : Icons.workspace_premium_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isAppFreeMode ? 'APP FREE MODE (NO PAYWALL)' : 'PAID SUBSCRIPTION MODE ACTIVE',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                                letterSpacing: 0.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isAppFreeMode
                                  ? 'All features are 100% FREE for all users'
                                  : 'Premium plans & paywall active in user app',
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (_loadingSubs) ...[
                        const SizedBox(width: 8),
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(color: Colors.white24),

                  // Monthly Subscription Toggle & Responsive Price Field
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isNarrow = constraints.maxWidth < 420;

                      return Column(
                        children: [
                          SwitchListTile(
                            title: const Text('Monthly Subscription Plan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                            subtitle: const Text('PATCH /api/admin/subscriptions/monthly', style: TextStyle(color: Colors.white70, fontSize: 10)),
                            secondary: const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 22),
                            value: _monthlySubActive,
                            onChanged: (val) => _updateSubscriptionPlan('monthly', val),
                            activeTrackColor: Colors.white,
                            activeThumbColor: AppTheme.primaryColor,
                            contentPadding: EdgeInsets.zero,
                          ),
                          if (isNarrow) ...[
                            TextFormField(
                              controller: _monthlyPriceController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              decoration: InputDecoration(
                                labelText: 'Monthly Plan Price (₹ / \$)',
                                labelStyle: const TextStyle(color: Colors.white70),
                                fillColor: Colors.white.withValues(alpha: 0.15),
                                prefixIcon: const Icon(Icons.currency_rupee_rounded, color: Colors.white),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _updateSubscriptionPlan('monthly', _monthlySubActive),
                                icon: const Icon(Icons.save_rounded, size: 16),
                                label: const Text('Save Monthly Price'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppTheme.primaryColor,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                          ] else ...[
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _monthlyPriceController,
                                    keyboardType: TextInputType.number,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    decoration: InputDecoration(
                                      labelText: 'Monthly Plan Price (₹ / \$)',
                                      labelStyle: const TextStyle(color: Colors.white70),
                                      fillColor: Colors.white.withValues(alpha: 0.15),
                                      prefixIcon: const Icon(Icons.currency_rupee_rounded, color: Colors.white),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                ElevatedButton.icon(
                                  onPressed: () => _updateSubscriptionPlan('monthly', _monthlySubActive),
                                  icon: const Icon(Icons.save_rounded, size: 16),
                                  label: const Text('Save Monthly'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: AppTheme.primaryColor,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  const Divider(color: Colors.white24),

                  // Weekly Subscription Toggle & Responsive Price Field
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isNarrow = constraints.maxWidth < 420;

                      return Column(
                        children: [
                          SwitchListTile(
                            title: const Text('Weekly Subscription Plan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                            subtitle: const Text('PATCH /api/admin/subscriptions/weekly', style: TextStyle(color: Colors.white70, fontSize: 10)),
                            secondary: const Icon(Icons.view_week_rounded, color: Colors.white, size: 22),
                            value: _weeklySubActive,
                            onChanged: (val) => _updateSubscriptionPlan('weekly', val),
                            activeTrackColor: Colors.white,
                            activeThumbColor: AppTheme.primaryColor,
                            contentPadding: EdgeInsets.zero,
                          ),
                          if (isNarrow) ...[
                            TextFormField(
                              controller: _weeklyPriceController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              decoration: InputDecoration(
                                labelText: 'Weekly Plan Price (₹ / \$)',
                                labelStyle: const TextStyle(color: Colors.white70),
                                fillColor: Colors.white.withValues(alpha: 0.15),
                                prefixIcon: const Icon(Icons.currency_rupee_rounded, color: Colors.white),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _updateSubscriptionPlan('weekly', _weeklySubActive),
                                icon: const Icon(Icons.save_rounded, size: 16),
                                label: const Text('Save Weekly Price'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppTheme.primaryColor,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                          ] else ...[
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _weeklyPriceController,
                                    keyboardType: TextInputType.number,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    decoration: InputDecoration(
                                      labelText: 'Weekly Plan Price (₹ / \$)',
                                      labelStyle: const TextStyle(color: Colors.white70),
                                      fillColor: Colors.white.withValues(alpha: 0.15),
                                      prefixIcon: const Icon(Icons.currency_rupee_rounded, color: Colors.white),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                ElevatedButton.icon(
                                  onPressed: () => _updateSubscriptionPlan('weekly', _weeklySubActive),
                                  icon: const Icon(Icons.save_rounded, size: 16),
                                  label: const Text('Save Weekly'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: AppTheme.primaryColor,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // LIVE SUBSCRIBERS & REVENUE ANALYTICS CARD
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.monetization_on_rounded, color: Colors.green, size: 24),
                          const SizedBox(width: 8),
                          const Text(
                            'Subscribers & Revenue Analytics',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      if (_loadingSubscribers)
                        const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('GET /api/admin/subscribers • Live Revenue & Subscription Sync', style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                  const SizedBox(height: 16),

                  // Revenue Metric Tiles
                  Row(
                    children: [
                      Expanded(
                        child: _buildRevenueMetricTile(
                          'Total Revenue',
                          '₹${_subscribersSummary['totalRevenue'] ?? 0}',
                          Icons.payments_rounded,
                          Colors.green,
                          isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildRevenueMetricTile(
                          'Active Premium',
                          '${_subscribersSummary['activeSubscribers'] ?? 0}',
                          Icons.workspace_premium_rounded,
                          Colors.amber,
                          isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildRevenueMetricTile(
                          'Total Subs',
                          '${_subscribersSummary['totalSubscribers'] ?? 0}',
                          Icons.people_alt_rounded,
                          Colors.blue,
                          isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Status Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('All Subscribers'),
                          selected: _subscriberStatusFilter == '',
                          onSelected: (_) {
                            setState(() => _subscriberStatusFilter = '');
                            _fetchSubscribers();
                          },
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          avatar: const Icon(Icons.check_circle_rounded, size: 16, color: Colors.green),
                          label: const Text('Active'),
                          selected: _subscriberStatusFilter == 'active',
                          onSelected: (val) {
                            setState(() => _subscriberStatusFilter = val ? 'active' : '');
                            _fetchSubscribers();
                          },
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          avatar: const Icon(Icons.cancel_rounded, size: 16, color: Colors.red),
                          label: const Text('Cancelled'),
                          selected: _subscriberStatusFilter == 'cancelled',
                          onSelected: (val) {
                            setState(() => _subscriberStatusFilter = val ? 'cancelled' : '');
                            _fetchSubscribers();
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Subscribers List
                  if (_subscribersList.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      child: Text('No subscriber records found yet.'),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _subscribersList.take(5).length,
                      itemBuilder: (context, idx) {
                        final sub = _subscribersList[idx];
                        final name = sub['displayName'] ?? sub['email'] ?? 'User';
                        final plan = sub['planCode'] ?? 'monthly';
                        final status = sub['status'] ?? 'active';
                        final price = sub['price'] ?? 99;

                        final isSubActive = status == 'active';

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: isSubActive ? Colors.green.withValues(alpha: 0.15) : Colors.red.withValues(alpha: 0.15),
                            child: Icon(isSubActive ? Icons.workspace_premium : Icons.person_off_rounded, color: isSubActive ? Colors.green : Colors.red, size: 20),
                          ),
                          title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text('Plan: $plan • Price: ₹$price • Status: $status', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit_note_rounded, color: AppTheme.primaryColor),
                            onPressed: () => _showEditSubscriberDialog(sub),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // LIVE APP UPDATE & FORCE UPDATE CONTROL CARD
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.system_update_rounded, color: AppTheme.primaryColor, size: 22),
                            const SizedBox(width: 8),
                            const Flexible(
                              child: Text(
                                'App Update & Force Update Control',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_loadingAppUpdate) ...[
                        const SizedBox(width: 8),
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'PATCH /api/admin/app-update • Control user update prompts in real time',
                    style: TextStyle(color: Colors.grey[500], fontSize: 11),
                  ),
                  const SizedBox(height: 16),

                  // Enable Update Prompt Switch
                  SwitchListTile(
                    title: const Text('Enable App Update Prompt', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: const Text('Show update dialog when user launches the app.', style: TextStyle(fontSize: 12)),
                    secondary: const Icon(Icons.notifications_active_rounded, color: Colors.blue),
                    value: _appUpdateEnabled,
                    onChanged: (val) => setState(() => _appUpdateEnabled = val),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const Divider(),

                  // Force Update Switch
                  SwitchListTile(
                    title: const Text('Force Update (Block Dismissal)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: const Text('User cannot dismiss update dialog until app is updated.', style: TextStyle(fontSize: 12)),
                    secondary: const Icon(Icons.error_outline_rounded, color: Colors.redAccent),
                    value: _forceUpdateEnabled,
                    onChanged: (val) => setState(() => _forceUpdateEnabled = val),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 16),

                  // Version & Build Number Inputs
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isNarrow = constraints.maxWidth < 450;
                      if (isNarrow) {
                        return Column(
                          children: [
                            TextFormField(
                              controller: _versionController,
                              decoration: const InputDecoration(
                                labelText: 'Latest App Version',
                                hintText: 'e.g. 1.2.0',
                                prefixIcon: Icon(Icons.numbers_rounded),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _buildNumberController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Latest Build Number',
                                hintText: 'e.g. 12',
                                prefixIcon: Icon(Icons.build_circle_rounded),
                              ),
                            ),
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _versionController,
                              decoration: const InputDecoration(
                                labelText: 'Latest App Version',
                                hintText: 'e.g. 1.2.0',
                                prefixIcon: Icon(Icons.numbers_rounded),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _buildNumberController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Latest Build Number',
                                hintText: 'e.g. 12',
                                prefixIcon: Icon(Icons.build_circle_rounded),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Update Title
                  TextFormField(
                    controller: _updateTitleController,
                    decoration: const InputDecoration(
                      labelText: 'Update Dialog Title',
                      hintText: 'e.g. New Update Available',
                      prefixIcon: Icon(Icons.title_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Update Message
                  TextFormField(
                    controller: _updateMessageController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Update Message for Users',
                      hintText: 'e.g. Please update CraftUs to the latest version for new features.',
                      prefixIcon: Icon(Icons.message_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Android & iOS URLs
                  TextFormField(
                    controller: _androidUrlController,
                    decoration: const InputDecoration(
                      labelText: 'Play Store URL (Android)',
                      hintText: 'https://play.google.com/store/apps/details?id=com.example.app',
                      prefixIcon: Icon(Icons.android_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _iosUrlController,
                    decoration: const InputDecoration(
                      labelText: 'App Store URL (iOS)',
                      hintText: 'https://apps.apple.com/app/id123456789',
                      prefixIcon: Icon(Icons.apple_rounded),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Save App Update Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _savingAppUpdate ? null : _saveAppUpdateConfig,
                      icon: _savingAppUpdate
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.cloud_upload_rounded),
                      label: Text(
                        _savingAppUpdate ? 'Broadcasting App Update...' : 'Save & Broadcast App Update Config',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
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
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _pushConfigured && _registeredDevicesCount > 0
                                  ? Icons.phonelink_ring_rounded
                                  : Icons.phone_android_rounded,
                              color: _registeredDevicesCount > 0 ? Colors.lightGreenAccent : Colors.amberAccent,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                _registeredDevicesCount > 0
                                    ? '🟢 $_registeredDevicesCount Active FCM Devices Connected'
                                    : '🟡 0 Active FCM Devices (User App launch par FCM token register hota hai)',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_loadingNotifications)
                        const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                    ],
                  ),
                  if (_notificationsHistory.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    const Divider(color: Colors.white24),
                    const Text('Recent Broadcast History:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 6),
                    ..._notificationsHistory.take(3).map((notif) {
                      final title = notif['title'] ?? 'Alert';
                      final body = notif['body'] ?? '';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4.0),
                        child: Text('• $title: $body', style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                      );
                    }),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // LIVE APP MAINTENANCE MODE CONTROL CARD
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _maintenanceMode
                      ? Colors.orange.withValues(alpha: 0.5)
                      : (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.grey.withValues(alpha: 0.12)),
                  width: _maintenanceMode ? 2 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.build_rounded, color: _maintenanceMode ? Colors.orange : AppTheme.primaryColor, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            _maintenanceMode ? 'App Maintenance Mode (ACTIVE)' : 'Global System Controls',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _maintenanceMode ? Colors.orange : (isDark ? Colors.white : Colors.black87),
                            ),
                          ),
                        ],
                      ),
                      if (_loadingMaintenance || _savingMaintenance)
                        const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('PATCH /api/admin/maintenance • Toggle Maintenance mode & user block message', style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                  const SizedBox(height: 14),

                  SwitchListTile(
                    title: const Text('App Maintenance Mode', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: const Text('Temporarily block user app access for server updates.', style: TextStyle(fontSize: 12)),
                    secondary: const Icon(Icons.build_rounded, color: Colors.orange),
                    value: _maintenanceMode,
                    onChanged: (val) => _saveMaintenanceMode(val),
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (_maintenanceMode) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _maintenanceTitleController,
                      decoration: const InputDecoration(
                        labelText: 'Maintenance Block Title',
                        hintText: 'e.g. Under Maintenance',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _maintenanceMessageController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'User Block Message',
                        hintText: 'e.g. Server update chal raha hai, thodi der baad try karein.',
                        prefixIcon: Icon(Icons.message_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _saveMaintenanceMode(_maintenanceMode),
                        icon: const Icon(Icons.save_rounded, size: 18),
                        label: const Text('Broadcast Maintenance Config'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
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
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueMetricTile(String title, String value, IconData icon, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: isDark ? Colors.white : color)),
          ),
          const SizedBox(height: 2),
          Text(title, style: TextStyle(fontSize: 10, color: Colors.grey[500], fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
