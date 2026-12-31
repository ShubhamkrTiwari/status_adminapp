import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';

class SendNotificationDialog extends StatefulWidget {
  final Function(String title, String message, String topic)? onSend;

  const SendNotificationDialog({super.key, this.onSend});

  @override
  State<SendNotificationDialog> createState() => _SendNotificationDialogState();
}

class _SendNotificationDialogState extends State<SendNotificationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _userIdController = TextEditingController();
  final _imageUrlController = TextEditingController();

  String _selectedTarget = 'all'; // 'all' | 'premium' | 'user'
  bool _isSending = false;

  final Map<String, String> _targetOptions = {
    'all': 'All Users (Global Broadcast)',
    'premium': 'Premium Users Only',
    'user': 'Single Specific User ID',
  };

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _userIdController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSending = true);

      final title = _titleController.text.trim();
      final body = _bodyController.text.trim();
      final userId = _userIdController.text.trim();
      final imageUrl = _imageUrlController.text.trim();

      if (ApiService.isAuthenticated) {
        final res = await ApiService.sendPushNotification(
          title: title,
          body: body,
          target: _selectedTarget,
          userId: _selectedTarget == 'user' ? userId : null,
          imageUrl: imageUrl.isNotEmpty ? imageUrl : null,
        );

        if (mounted) {
          setState(() => _isSending = false);

          if (res['success'] == true && res['data'] != null) {
            final data = res['data'];
            final int sentCount = data['sentCount'] ?? 0;
            final int totalTokens = data['totalTokens'] ?? 0;
            final String rawMsg = data['message'] ?? 'Notification processed';

            final String finalMsg = (totalTokens == 0)
                ? '⚡ Notification saved! (Server par abhi 0 active FCM user devices registered hain. User App launch hone par FCM token automatically register ho jaayega.)'
                : '⚡ $rawMsg! ($sentCount/$totalTokens FCM devices notified)';

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: totalTokens > 0 ? Colors.green : Colors.orange,
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.only(bottom: 84, left: 16, right: 16),
                content: Text(finalMsg),
                duration: const Duration(seconds: 5),
              ),
            );
            if (widget.onSend != null) {
              widget.onSend!(title, body, _selectedTarget);
            }
            Navigator.of(context).pop();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.only(bottom: 84, left: 16, right: 16),
                content: Text('Push Error: ${res['error']}'),
                duration: const Duration(seconds: 5),
              ),
            );
          }
        }
      } else {
        if (mounted) {
          setState(() => _isSending = false);
          if (widget.onSend != null) {
            widget.onSend!(title, body, _selectedTarget);
          }
          Navigator.of(context).pop();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 8),
                          const Flexible(
                            child: Text(
                              'Send Push Notification',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Target Selector Dropdown
                DropdownButtonFormField<String>(
                  initialValue: _selectedTarget,
                  decoration: const InputDecoration(
                    labelText: 'Target Audience Target',
                    prefixIcon: Icon(Icons.group_rounded),
                  ),
                  items: _targetOptions.entries.map((entry) {
                    return DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value, style: const TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedTarget = val);
                  },
                ),
                const SizedBox(height: 14),

                // Single User ID Field (visible when target == 'user')
                if (_selectedTarget == 'user') ...[
                  TextFormField(
                    controller: _userIdController,
                    decoration: const InputDecoration(
                      labelText: 'Specific User ID',
                      hintText: 'Enter MongoDB User ID',
                      prefixIcon: Icon(Icons.person_rounded),
                    ),
                    validator: (val) {
                      if (_selectedTarget == 'user' && (val == null || val.trim().isEmpty)) {
                        return 'User ID is required for single target';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                ],

                // Notification Title
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Notification Title',
                    hintText: 'e.g. New Trending Status Uploaded!',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Title is required';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Notification Body / Message
                TextFormField(
                  controller: _bodyController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notification Body / Message',
                    hintText: 'e.g. Check out the latest romantic video status now...',
                    prefixIcon: Icon(Icons.message_rounded),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Body message is required';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Optional Image URL
                TextFormField(
                  controller: _imageUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Banner Image URL (Optional)',
                    hintText: 'https://images.unsplash.com/...',
                    prefixIcon: Icon(Icons.image_search_rounded),
                  ),
                ),
                const SizedBox(height: 22),

                // Send Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSending ? null : _send,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _isSending
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.send_rounded),
                          const SizedBox(width: 8),
                          Text(
                            _isSending ? 'Sending FCM Alert...' : 'Broadcast Push Notification',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
