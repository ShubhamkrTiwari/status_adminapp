import 'package:flutter/material.dart';
import '../../models/status_models.dart';
import '../../theme/app_theme.dart';

class UploadStatusDialog extends StatefulWidget {
  final List<StatusCategory> categories;
  final Function(StatusItem) onAdd;

  const UploadStatusDialog({
    super.key,
    required this.categories,
    required this.onAdd,
  });

  @override
  State<UploadStatusDialog> createState() => _UploadStatusDialogState();
}

class _UploadStatusDialogState extends State<UploadStatusDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _mediaUrlController = TextEditingController();
  final _thumbUrlController = TextEditingController();
  final _quoteController = TextEditingController();
  final _tagsController = TextEditingController();

  StatusType _selectedType = StatusType.video;
  late String _selectedCategory;
  String _selectedLanguage = 'Hindi';
  bool _isTrending = false;
  bool _isFeatured = false;
  bool _isUploading = false;
  double _uploadProgress = 0.0;

  // File Upload Mode vs Direct URL Mode
  bool _isLocalFileMode = true;
  String? _selectedFileName;
  String? _selectedFileExtension;
  String? _selectedFileSize;

  final List<String> _languages = [
    'Hindi',
    'English',
    'Punjabi',
    'Bhojpuri',
    'Haryanvi',
    'Gujarati',
    'Marathi',
    'Tamil/Telugu',
  ];

  final List<Map<String, String>> _sampleMediaPresets = [
    {
      'title': 'Sunset Romantic Vibes (MP4)',
      'thumb': 'https://images.unsplash.com/photo-1518173946687-a4c8a383392e?q=80&w=400',
      'media': 'https://sample-videos.com/video123/mp4/720/big_buck_bunny_720p_1mb.mp4',
      'type': 'video',
      'ext': 'MP4',
      'size': '8.4 MB'
    },
    {
      'title': 'Neon Drift Supercar (MOV)',
      'thumb': 'https://images.unsplash.com/photo-1503376780353-7e6692767b70?q=80&w=400',
      'media': 'https://sample-videos.com/video123/mp4/720/big_buck_bunny_720p_1mb.mp4',
      'type': 'video',
      'ext': 'MOV',
      'size': '14.2 MB'
    },
    {
      'title': 'Monsoon Coffee Rain (WEBP Image)',
      'thumb': 'https://images.unsplash.com/photo-1515694346937-94d85e41e6f0?q=80&w=400',
      'media': 'https://images.unsplash.com/photo-1515694346937-94d85e41e6f0?q=80&w=800',
      'type': 'image',
      'ext': 'WEBP',
      'size': '1.2 MB'
    },
    {
      'title': 'Attitude Bike Rider (PNG HD)',
      'thumb': 'https://images.unsplash.com/photo-1558981806-ec527fa84c39?q=80&w=400',
      'media': 'https://images.unsplash.com/photo-1558981806-ec527fa84c39?q=80&w=800',
      'type': 'image',
      'ext': 'PNG',
      'size': '2.6 MB'
    },
    {
      'title': 'Funny Dancing GIF Animation',
      'thumb': 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?q=80&w=400',
      'media': 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?q=80&w=800',
      'type': 'image',
      'ext': 'GIF',
      'size': '3.1 MB'
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.categories.isNotEmpty ? widget.categories.first.name : 'General';
    _applyPreset(_sampleMediaPresets.first);
  }

  void _applyPreset(Map<String, String> preset) {
    setState(() {
      _titleController.text = preset['title']!;
      _thumbUrlController.text = preset['thumb']!;
      _mediaUrlController.text = preset['media']!;
      _selectedFileName = preset['title']!;
      _selectedFileExtension = preset['ext']!;
      _selectedFileSize = preset['size']!;
      if (preset['type'] == 'video') {
        _selectedType = StatusType.video;
      } else if (preset['type'] == 'image') {
        _selectedType = StatusType.image;
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _mediaUrlController.dispose();
    _thumbUrlController.dispose();
    _quoteController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isUploading = true;
        _uploadProgress = 0.1;
      });

      // Simulating file upload progress 0% -> 100%
      for (int i = 1; i <= 10; i++) {
        await Future.delayed(const Duration(milliseconds: 120));
        if (mounted) {
          setState(() {
            _uploadProgress = i / 10;
          });
        }
      }

      final newItem = StatusItem(
        id: 'st_${DateTime.now().millisecondsSinceEpoch}',
        title: _titleController.text.trim(),
        category: _selectedCategory,
        type: _selectedType,
        thumbnailUrl: _thumbUrlController.text.trim().isNotEmpty
            ? _thumbUrlController.text.trim()
            : 'https://images.unsplash.com/photo-1518173946687-a4c8a383392e?q=80&w=400',
        mediaUrl: _mediaUrlController.text.trim(),
        textQuote: _quoteController.text.trim(),
        viewsCount: 0,
        downloadsCount: 0,
        likesCount: 0,
        isTrending: _isTrending,
        isFeatured: _isFeatured,
        approvalStatus: ApprovalStatus.approved,
        createdAt: DateTime.now(),
      );

      widget.onAdd(newItem);
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 580),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 450;

            final categoryDropdown = DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_rounded),
              ),
              items: widget.categories.map((cat) {
                return DropdownMenuItem(
                  value: cat.name,
                  child: Text(cat.name, style: const TextStyle(fontSize: 13)),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCategory = val);
              },
            );

            final languageDropdown = DropdownButtonFormField<String>(
              initialValue: _selectedLanguage,
              decoration: const InputDecoration(
                labelText: 'Language',
                prefixIcon: Icon(Icons.translate_rounded),
              ),
              items: _languages.map((lang) {
                return DropdownMenuItem(
                  value: lang,
                  child: Text(lang, style: const TextStyle(fontSize: 13)),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedLanguage = val);
              },
            );

            return SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Dialog Header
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
                                child: const Icon(Icons.cloud_upload_rounded, color: Colors.white, size: 22),
                              ),
                              const SizedBox(width: 10),
                              const Flexible(
                                child: Text(
                                  'Upload New Status',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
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
                    const SizedBox(height: 16),

                    // Format Selector Chips
                    const Text(
                      'Select Status Content Type',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 8),

                    if (isNarrow)
                      Column(
                        children: [
                          _buildFormatChipSingle(
                            type: StatusType.video,
                            label: 'VIDEO STATUS',
                            subLabel: 'MP4, MOV, MKV, AVI, WEBM',
                            icon: Icons.videocam_rounded,
                            color: const Color(0xFFEC4899),
                          ),
                          const SizedBox(height: 6),
                          _buildFormatChipSingle(
                            type: StatusType.image,
                            label: 'IMAGE STATUS',
                            subLabel: 'JPG, PNG, GIF, WEBP',
                            icon: Icons.image_rounded,
                            color: const Color(0xFF0EA5E9),
                          ),
                          const SizedBox(height: 6),
                          _buildFormatChipSingle(
                            type: StatusType.quote,
                            label: 'QUOTE STATUS',
                            subLabel: 'Text, Shayari, Quote',
                            icon: Icons.format_quote_rounded,
                            color: const Color(0xFF8B5CF6),
                          ),
                        ],
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: _buildFormatChipSingle(
                              type: StatusType.video,
                              label: 'VIDEO STATUS',
                              subLabel: 'MP4, MOV, MKV',
                              icon: Icons.videocam_rounded,
                              color: const Color(0xFFEC4899),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _buildFormatChipSingle(
                              type: StatusType.image,
                              label: 'IMAGE STATUS',
                              subLabel: 'JPG, PNG, GIF',
                              icon: Icons.image_rounded,
                              color: const Color(0xFF0EA5E9),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _buildFormatChipSingle(
                              type: StatusType.quote,
                              label: 'QUOTE STATUS',
                              subLabel: 'Shayari, Quote',
                              icon: Icons.format_quote_rounded,
                              color: const Color(0xFF8B5CF6),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),

                    // Supported Format Badges Bar
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded, size: 16, color: AppTheme.primaryColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _selectedType == StatusType.video
                                  ? 'Supported Video Formats: .MP4, .MOV, .MKV, .AVI, .WEBM'
                                  : (_selectedType == StatusType.image
                                      ? 'Supported Image Formats: .JPG, .PNG, .GIF, .WEBP, .SVG'
                                      : 'Supported Quote Formats: Hindi Shayari, English Quotes, Gradient Text'),
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isDark ? Colors.grey[300] : Colors.grey[700]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Upload Source Selection (File Picker vs CDN URL)
                    if (_selectedType != StatusType.quote) ...[
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              avatar: const Icon(Icons.folder_zip_rounded, size: 16),
                              label: const Text('Local File Picker'),
                              selected: _isLocalFileMode,
                              onSelected: (val) => setState(() => _isLocalFileMode = true),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              avatar: const Icon(Icons.link_rounded, size: 16),
                              label: const Text('Direct CDN / Web URL'),
                              selected: !_isLocalFileMode,
                              onSelected: (val) => setState(() => _isLocalFileMode = false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // File Picker Container (Simulated Device Media Picker)
                      if (_isLocalFileMode) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppTheme.primaryColor.withValues(alpha: 0.25),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryColor.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _selectedType == StatusType.video ? Icons.video_library_rounded : Icons.photo_library_rounded,
                                      color: AppTheme.primaryColor,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _selectedFileName ?? 'Select Media File from Device',
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _selectedFileSize != null
                                              ? 'Format: ${_selectedFileExtension ?? "N/A"} • Size: $_selectedFileSize'
                                              : 'Supports HD Video & Ultra-Res Images',
                                          style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Text('Quick Preset Demo Files:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                              const SizedBox(height: 6),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: _sampleMediaPresets.map((preset) {
                                    final isSelected = _selectedFileName == preset['title'];
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8.0),
                                      child: ActionChip(
                                        avatar: Icon(
                                          preset['type'] == 'video' ? Icons.play_circle_fill : Icons.image,
                                          size: 14,
                                          color: isSelected ? Colors.white : AppTheme.primaryColor,
                                        ),
                                        label: Text('${preset['ext']} (${preset['size']})'),
                                        backgroundColor: isSelected ? AppTheme.primaryColor : null,
                                        labelStyle: TextStyle(
                                          color: isSelected ? Colors.white : null,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        onPressed: () => _applyPreset(preset),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ] else ...[
                        TextFormField(
                          controller: _mediaUrlController,
                          decoration: const InputDecoration(
                            labelText: 'Direct Media URL (.mp4 / .jpg / .gif / .webp)',
                            prefixIcon: Icon(Icons.link_rounded),
                            hintText: 'https://cdn.example.com/media/status_file.mp4',
                          ),
                          validator: (val) {
                            if (!_isLocalFileMode && _selectedType != StatusType.quote && (val == null || val.trim().isEmpty)) {
                              return 'Media URL is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                      ],
                    ],

                    // Title Input
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Status Title',
                        prefixIcon: Icon(Icons.title_rounded),
                        hintText: 'e.g. Romantic Sunset Rain Video 2025',
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Please enter title';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Category & Language
                    if (isNarrow) ...[
                      categoryDropdown,
                      const SizedBox(height: 14),
                      languageDropdown,
                    ] else ...[
                      Row(
                        children: [
                          Expanded(child: categoryDropdown),
                          const SizedBox(width: 12),
                          Expanded(child: languageDropdown),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),

                    // Quote field if type is Quote
                    if (_selectedType == StatusType.quote) ...[
                      TextFormField(
                        controller: _quoteController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Quote Text / Shayari',
                          prefixIcon: Icon(Icons.format_quote_rounded),
                          hintText: 'Enter beautiful romantic or motivational quote...',
                        ),
                        validator: (val) {
                          if (_selectedType == StatusType.quote && (val == null || val.trim().isEmpty)) {
                            return 'Please enter quote text';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Thumbnail Cover Image URL
                    TextFormField(
                      controller: _thumbUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Thumbnail Cover URL',
                        prefixIcon: Icon(Icons.image_search_rounded),
                        hintText: 'https://images.unsplash.com/...',
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Hashtags Input
                    TextFormField(
                      controller: _tagsController,
                      decoration: const InputDecoration(
                        labelText: 'Search Tags / Hashtags',
                        prefixIcon: Icon(Icons.tag_rounded),
                        hintText: '#romantic #whatsappstatus #reels #attitude',
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Feature Switches
                    Row(
                      children: [
                        Expanded(
                          child: SwitchListTile(
                            title: const Text('Mark Trending', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            secondary: const Icon(Icons.whatshot_rounded, color: Colors.orange, size: 18),
                            value: _isTrending,
                            onChanged: (val) => setState(() => _isTrending = val),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        Expanded(
                          child: SwitchListTile(
                            title: const Text('Mark Featured', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            secondary: const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                            value: _isFeatured,
                            onChanged: (val) => setState(() => _isFeatured = val),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Upload Progress Bar indicator if submitting
                    if (_isUploading) ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Uploading Media to Cloud Storage...',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                              ),
                              Text(
                                '${(_uploadProgress * 100).toInt()}%',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: _uploadProgress,
                              minHeight: 8,
                              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.15),
                              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ],

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isUploading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.cloud_upload_rounded),
                            const SizedBox(width: 8),
                            Text(
                              _isUploading ? 'Uploading Media...' : 'Publish Status Now',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFormatChipSingle({
    required StatusType type,
    required String label,
    required String subLabel,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedType == type;

    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color : Colors.grey.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey[600], size: 20),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isSelected ? color : Colors.grey[600],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subLabel,
              style: TextStyle(
                fontSize: 8,
                color: isSelected ? color.withValues(alpha: 0.8) : Colors.grey[500],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
