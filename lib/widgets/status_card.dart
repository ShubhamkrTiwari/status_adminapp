import 'package:flutter/material.dart';

import '../models/status_models.dart';
import '../theme/app_theme.dart';

class StatusCard extends StatelessWidget {
  final StatusItem status;
  final VoidCallback onDelete;
  final VoidCallback onToggleTrending;
  final VoidCallback onToggleFeatured;
  final VoidCallback? onEdit;
  final bool isGridView;

  const StatusCard({
    super.key,
    required this.status,
    required this.onDelete,
    required this.onToggleTrending,
    required this.onToggleFeatured,
    this.onEdit,
    this.isGridView = true,
  });

  IconData _getTypeIcon(StatusType type) {
    switch (type) {
      case StatusType.video:
        return Icons.play_circle_fill_rounded;
      case StatusType.image:
        return Icons.image_rounded;
      case StatusType.quote:
        return Icons.format_quote_rounded;
    }
  }

  Color _getTypeColor(StatusType type) {
    switch (type) {
      case StatusType.video:
        return const Color(0xFFEC4899); // Pink
      case StatusType.image:
        return const Color(0xFF0EA5E9); // Sky Blue
      case StatusType.quote:
        return const Color(0xFF8B5CF6); // Purple
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (!isGridView) {
      return _buildListTile(context, isDark);
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Media Thumbnail / Header
          Expanded(
            flex: 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (status.type == StatusType.quote)
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _getTypeColor(status.type).withValues(alpha: 0.8),
                          AppTheme.primaryColor.withValues(alpha: 0.9),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: const EdgeInsets.all(8),
                    alignment: Alignment.center,
                    child: Text(
                      '"${status.textQuote}"',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  )
                else
                  Image.network(
                    status.thumbnailUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: isDark ? const Color(0xFF334155) : Colors.grey[300],
                      child: const Center(
                        child: Icon(Icons.broken_image_rounded, size: 36, color: Colors.grey),
                      ),
                    ),
                  ),

                // Top Gradient overlay
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 44,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black54, Colors.transparent],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),

                // Media Type Badge
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getTypeIcon(status.type),
                          color: _getTypeColor(status.type),
                          size: 12,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          status.type.name.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Action Menu (Top Right)
                Positioned(
                  top: 4,
                  right: 4,
                  child: PopupMenuButton<String>(
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.more_vert_rounded, color: Colors.white, size: 16),
                    ),
                    onSelected: (val) {
                      if (val == 'delete') onDelete();
                      if (val == 'edit' && onEdit != null) onEdit!();
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_rounded, size: 18),
                            SizedBox(width: 8),
                            Text('Edit Details'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18),
                            SizedBox(width: 8),
                            Text('Delete Status', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Video Play Overlay if Video
                if (status.type == StatusType.video)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Details Section (Wrapped in FittedBox so it never overflows vertically inside flex)
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 160, // Fixed logical constraint for internal scale-down
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        status.title.isNotEmpty ? status.title : 'Untitled Status',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          status.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9,
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Metrics Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildMetric(Icons.remove_red_eye_rounded, '${status.viewsCount}', Colors.blue),
                          _buildMetric(Icons.file_download_rounded, '${status.downloadsCount}', Colors.green),
                          _buildMetric(Icons.favorite_rounded, '${status.likesCount}', Colors.redAccent),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Toggles Row (Trending & Featured)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: onToggleTrending,
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    status.isTrending ? Icons.whatshot_rounded : Icons.whatshot_outlined,
                                    size: 14,
                                    color: status.isTrending ? Colors.orange : Colors.grey,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    'Trend',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: status.isTrending ? FontWeight.bold : FontWeight.normal,
                                      color: status.isTrending ? Colors.orange : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: onToggleFeatured,
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    status.isFeatured ? Icons.star_rounded : Icons.star_outline_rounded,
                                    size: 14,
                                    color: status.isFeatured ? Colors.amber : Colors.grey,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    'Feature',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: status.isFeatured ? FontWeight.bold : FontWeight.normal,
                                      color: status.isFeatured ? Colors.amber : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListTile(BuildContext context, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 65,
                height: 65,
                child: status.type == StatusType.quote
                    ? Container(
                        color: _getTypeColor(status.type),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(4),
                        child: Text(
                          '"${status.textQuote}"',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontStyle: FontStyle.italic),
                        ),
                      )
                    : Image.network(
                        status.thumbnailUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[300],
                          child: const Icon(Icons.broken_image, size: 24),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 10),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getTypeColor(status.type).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_getTypeIcon(status.type), size: 11, color: _getTypeColor(status.type)),
                            const SizedBox(width: 3),
                            Text(
                              status.type.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                color: _getTypeColor(status.type),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          status.category,
                          style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    status.title.isNotEmpty ? status.title : 'Untitled Status',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        _buildMetric(Icons.remove_red_eye_rounded, '${status.viewsCount}', Colors.blue),
                        const SizedBox(width: 10),
                        _buildMetric(Icons.file_download_rounded, '${status.downloadsCount}', Colors.green),
                        const SizedBox(width: 10),
                        _buildMetric(Icons.favorite_rounded, '${status.likesCount}', Colors.redAccent),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 4),

            // Responsive Action Icons (FittedBox to prevent horizontal overflow on narrow screens)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    iconSize: 20,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      status.isTrending ? Icons.whatshot_rounded : Icons.whatshot_outlined,
                      color: status.isTrending ? Colors.orange : Colors.grey,
                    ),
                    tooltip: 'Toggle Trending',
                    onPressed: onToggleTrending,
                  ),
                  IconButton(
                    iconSize: 20,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      status.isFeatured ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: status.isFeatured ? Colors.amber : Colors.grey,
                    ),
                    tooltip: 'Toggle Featured',
                    onPressed: onToggleFeatured,
                  ),
                  IconButton(
                    iconSize: 20,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                    tooltip: 'Delete',
                    onPressed: onDelete,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 2),
        Text(
          text,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
        ),
      ],
    );
  }
}
