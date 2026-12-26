import 'package:flutter/material.dart';
import '../../models/status_models.dart';
import '../../theme/app_theme.dart';

class AddCategoryDialog extends StatefulWidget {
  final Function(StatusCategory) onAdd;

  const AddCategoryDialog({super.key, required this.onAdd});

  @override
  State<AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<AddCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  IconData _selectedIcon = Icons.star_rounded;
  Color _selectedColor = const Color(0xFF6366F1);
  bool _isTrending = false;

  final List<IconData> _iconOptions = [
    Icons.celebration_rounded,
    Icons.auto_awesome_rounded,
    Icons.favorite_rounded,
    Icons.local_fire_department_rounded,
    Icons.water_drop_rounded,
    Icons.lightbulb_rounded,
    Icons.wb_sunny_rounded,
    Icons.emoji_emotions_rounded,
    Icons.how_to_vote_rounded,
    Icons.campaign_rounded,
    Icons.music_note_rounded,
    Icons.movie_rounded,
    Icons.fitness_center_rounded,
    Icons.nightlife_rounded,
    Icons.star_rounded,
    Icons.flash_on_rounded,
  ];

  final List<Color> _colorOptions = [
    const Color(0xFF6366F1), // Indigo
    const Color(0xFFEC4899), // Pink
    const Color(0xFFF97316), // Orange
    const Color(0xFF3B82F6), // Blue
    const Color(0xFF10B981), // Emerald
    const Color(0xFF8B5CF6), // Purple
    const Color(0xFFEAB308), // Yellow
    const Color(0xFFEF4444), // Red
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final newCat = StatusCategory(
        id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        icon: _selectedIcon,
        color: _selectedColor,
        itemCount: 0,
        isTrending: _isTrending,
      );

      widget.onAdd(newCat);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 480),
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
                          const Icon(Icons.category_rounded, color: AppTheme.primaryColor, size: 26),
                          const SizedBox(width: 8),
                          const Flexible(
                            child: Text(
                              'Create Category',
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

                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Category Name',
                    hintText: 'e.g. Dialogue & Drama',
                    prefixIcon: Icon(Icons.label_rounded),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Category name required';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                const Text('Select Category Icon:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _iconOptions.map((icon) {
                    final isSelected = _selectedIcon == icon;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedIcon = icon),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected ? _selectedColor : Colors.transparent,
                          border: Border.all(
                            color: isSelected ? Colors.transparent : Colors.grey.withValues(alpha: 0.3),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          icon,
                          color: isSelected ? Colors.white : Colors.grey[600],
                          size: 20,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                const Text('Select Accent Color:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _colorOptions.map((color) {
                    final isSelected = _selectedColor == color;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = color),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.white : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: isSelected
                              ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8, spreadRadius: 1)]
                              : [],
                        ),
                        child: isSelected ? const Icon(Icons.check_rounded, color: Colors.white, size: 20) : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                SwitchListTile(
                  title: const Text('Mark as Hot / Trending Category', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  value: _isTrending,
                  onChanged: (val) => setState(() => _isTrending = val),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Save Category', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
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
