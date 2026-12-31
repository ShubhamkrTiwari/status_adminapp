import 'package:flutter/material.dart';
import '../controllers/admin_controller.dart';
import '../models/status_models.dart';
import '../theme/app_theme.dart';
import '../widgets/status_card.dart';
import '../widgets/dialogs/upload_status_dialog.dart';

class StatusManagementTab extends StatefulWidget {
  final AdminController controller;

  const StatusManagementTab({super.key, required this.controller});

  @override
  State<StatusManagementTab> createState() => _StatusManagementTabState();
}

class _StatusManagementTabState extends State<StatusManagementTab> {
  bool _isGridView = true;

  void _showUploadDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => UploadStatusDialog(
        categories: widget.controller.categories,
        onAdd: (item) {
          widget.controller.addStatus(item);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Status uploaded successfully!')),
          );
        },
      ),
    );
  }

  void _confirmDeleteStatus(BuildContext context, String id, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 24),
            SizedBox(width: 8),
            Text('Delete Status Upload?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Text('Are you sure you want to permanently delete "$title"? This will remove the media file from the live server.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              final nav = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              nav.pop();
              final success = await widget.controller.deleteStatus(id);
              if (success) {
                messenger.showSnackBar(
                  const SnackBar(
                    backgroundColor: Colors.red,
                    content: Text('⚡ Status upload and media file deleted from live server!'),
                  ),
                );
              }
            },
            icon: const Icon(Icons.delete_forever_rounded, size: 18),
            label: const Text('Delete Permanently'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final filteredList = controller.filteredStatuses;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        // Top Filter Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search & Grid/List Toggle Row
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (val) => controller.setSearchQuery(val),
                      decoration: InputDecoration(
                        hintText: 'Search status title, quote or category...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: controller.searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () => controller.setSearchQuery(''),
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Grid/List toggle button
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.grid_view_rounded,
                            color: _isGridView ? AppTheme.primaryColor : Colors.grey,
                          ),
                          onPressed: () => setState(() => _isGridView = true),
                          tooltip: 'Grid View',
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.view_list_rounded,
                            color: !_isGridView ? AppTheme.primaryColor : Colors.grey,
                          ),
                          onPressed: () => setState(() => _isGridView = false),
                          tooltip: 'List View',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Categories Horizontal Scroll Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All Categories'),
                      selected: controller.selectedCategory == 'All',
                      onSelected: (_) => controller.setCategory('All'),
                    ),
                    const SizedBox(width: 8),
                    ...controller.categories.map((cat) {
                      final isSelected = controller.selectedCategory == cat.name;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          avatar: Icon(cat.icon, size: 16, color: isSelected ? Colors.white : cat.color),
                          label: Text('${cat.name} (${cat.itemCount})'),
                          selected: isSelected,
                          onSelected: (_) => controller.setCategory(cat.name),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Format Filter Pills (All, Video, Image, Quote, Trending, Featured)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      avatar: const Icon(Icons.videocam_rounded, size: 16, color: Color(0xFFEC4899)),
                      label: const Text('Videos'),
                      selected: controller.selectedType == StatusType.video,
                      onSelected: (selected) {
                        controller.setTypeFilter(selected ? StatusType.video : null);
                      },
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: const Icon(Icons.image_rounded, size: 16, color: Color(0xFF0EA5E9)),
                      label: const Text('Images'),
                      selected: controller.selectedType == StatusType.image,
                      onSelected: (selected) {
                        controller.setTypeFilter(selected ? StatusType.image : null);
                      },
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: const Icon(Icons.format_quote_rounded, size: 16, color: Color(0xFF8B5CF6)),
                      label: const Text('Quotes'),
                      selected: controller.selectedType == StatusType.quote,
                      onSelected: (selected) {
                        controller.setTypeFilter(selected ? StatusType.quote : null);
                      },
                    ),
                    const SizedBox(width: 12),
                    const VerticalDivider(width: 1, indent: 6, endIndent: 6),
                    const SizedBox(width: 12),
                    FilterChip(
                      avatar: const Icon(Icons.whatshot_rounded, size: 16, color: Colors.orange),
                      label: const Text('Trending'),
                      selected: controller.showTrendingOnly,
                      onSelected: (_) => controller.toggleTrendingFilter(),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                      label: const Text('Featured'),
                      selected: controller.showFeaturedOnly,
                      onSelected: (_) => controller.toggleFeaturedFilter(),
                    ),
                    if (controller.selectedCategory != 'All' ||
                        controller.selectedType != null ||
                        controller.showTrendingOnly ||
                        controller.showFeaturedOnly ||
                        controller.searchQuery.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      TextButton.icon(
                        onPressed: () => controller.clearFilters(),
                        icon: const Icon(Icons.restart_alt_rounded, size: 16),
                        label: const Text('Reset Filters', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),

        // Main Status Content Body
        Expanded(
          child: RefreshIndicator(
            color: AppTheme.primaryColor,
            backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
            onRefresh: () async {
              await controller.fetchLiveTemplates();
            },
            child: Stack(
            children: [
              filteredList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 14),
                          const Text(
                            'No Statuses Found',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Try adjusting your search query or filter tags.',
                            style: TextStyle(color: Colors.grey[500], fontSize: 13),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => controller.clearFilters(),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Clear All Filters'),
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(20),
                      child: _isGridView
                          ? LayoutBuilder(
                              builder: (context, constraints) {
                                int count = 2;
                                double childAspectRatio = 0.82;

                                if (constraints.maxWidth > 1100) {
                                  count = 5;
                                  childAspectRatio = 0.85;
                                } else if (constraints.maxWidth > 850) {
                                  count = 4;
                                  childAspectRatio = 0.82;
                                } else if (constraints.maxWidth > 600) {
                                  count = 3;
                                  childAspectRatio = 0.80;
                                } else if (constraints.maxWidth > 400) {
                                  count = 2;
                                  childAspectRatio = 0.72;
                                } else {
                                  count = 1;
                                  childAspectRatio = 1.1;
                                }

                                return GridView.builder(
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: count,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                    childAspectRatio: childAspectRatio,
                                  ),
                                  itemCount: filteredList.length,
                                  itemBuilder: (context, i) {
                                    final status = filteredList[i];
                                    return StatusCard(
                                      status: status,
                                      isGridView: true,
                                      onDelete: () => _confirmDeleteStatus(context, status.id, status.title),
                                      onToggleTrending: () => controller.toggleTrending(status.id),
                                      onToggleFeatured: () => controller.toggleFeatured(status.id),
                                    );
                                  },
                                );
                              },
                            )
                          : ListView.builder(
                              itemCount: filteredList.length,
                              itemBuilder: (context, i) {
                                final status = filteredList[i];
                                return StatusCard(
                                  status: status,
                                  isGridView: false,
                                  onDelete: () => _confirmDeleteStatus(context, status.id, status.title),
                                  onToggleTrending: () => controller.toggleTrending(status.id),
                                  onToggleFeatured: () => controller.toggleFeatured(status.id),
                                );
                              },
                            ),
                    ),

              // Floating Action Button
              Positioned(
                bottom: 24,
                right: 24,
                child: FloatingActionButton.extended(
                  onPressed: () => _showUploadDialog(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Status', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
}
