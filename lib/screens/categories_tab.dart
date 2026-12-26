import 'package:flutter/material.dart';
import '../controllers/admin_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/category_card.dart';
import '../widgets/dialogs/add_category_dialog.dart';

class CategoriesTab extends StatelessWidget {
  final AdminController controller;

  const CategoriesTab({super.key, required this.controller});

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AddCategoryDialog(
        onAdd: (cat) {
          controller.addCategory(cat);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Category added successfully!')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = controller.categories;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      color: AppTheme.primaryColor,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      onRefresh: () async {
        await controller.fetchLiveTemplates();
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with Wrap to prevent overflow on small viewports
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 450),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status Categories',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Manage content tags and categories for status classification.',
                      style: TextStyle(color: Colors.grey[500], fontSize: 13),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddDialog(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Category'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Categories Grid
          LayoutBuilder(
            builder: (context, constraints) {
              int count = 2;
              double aspectRatio = 1.3;

              if (constraints.maxWidth > 900) {
                count = 4;
                aspectRatio = 1.4;
              } else if (constraints.maxWidth > 550) {
                count = 3;
                aspectRatio = 1.3;
              } else {
                count = 1;
                aspectRatio = 2.4;
              }

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: count,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: aspectRatio,
                ),
                itemCount: categories.length,
                itemBuilder: (context, i) {
                  final cat = categories[i];
                  return CategoryCard(
                    category: cat,
                    onTap: () {
                      controller.setCategory(cat.name);
                      controller.setTabIndex(1); // Jump to status tab filtered by this category
                    },
                    onDelete: () {
                      controller.deleteCategory(cat.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Category "${cat.name}" deleted.')),
                      );
                    },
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
}
