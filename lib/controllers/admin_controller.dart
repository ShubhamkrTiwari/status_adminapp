import 'package:flutter/material.dart';
import '../models/status_models.dart';
import '../services/api_service.dart';

class AdminController extends ChangeNotifier {
  bool _isDarkMode = true;
  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  // Selected Tab Index
  int _selectedTabIndex = 0;
  int get selectedTabIndex => _selectedTabIndex;

  void setTabIndex(int index) {
    _selectedTabIndex = index;
    notifyListeners();
  }

  // Filter & Search
  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String _selectedCategory = 'All';
  String get selectedCategory => _selectedCategory;

  StatusType? _selectedType;
  StatusType? get selectedType => _selectedType;

  bool _showTrendingOnly = false;
  bool get showTrendingOnly => _showTrendingOnly;

  bool _showFeaturedOnly = false;
  bool get showFeaturedOnly => _showFeaturedOnly;

  // Live Server Stats & Templates
  Map<String, dynamic>? _liveServerStats;
  Map<String, dynamic>? get liveServerStats => _liveServerStats;

  Future<void> fetchLiveStats() async {
    if (ApiService.isAuthenticated) {
      final res = await ApiService.getDashboardStats();
      if (res['success'] == true && res['data'] != null) {
        final data = res['data'];
        _liveServerStats = (data['stats'] is Map) ? data['stats'] : data;
        notifyListeners();
      }
      await fetchLiveTemplates();
    }
  }

  Future<void> fetchLiveTemplates() async {
    if (ApiService.isAuthenticated) {
      final res = await ApiService.getTemplates();
      if (res['success'] == true && res['data'] != null) {
        final List rawList = res['data']['templates'] ?? res['data']['data'] ?? [];
        final List<StatusItem> loadedItems = [];

        for (var t in rawList) {
          if (t is Map) {
            final id = t['_id']?.toString() ?? t['id']?.toString() ?? '';
            final title = t['title']?.toString() ?? 'Official Status';
            final category = t['category']?.toString() ?? 'General';
            final quote = t['quote']?.toString() ?? t['textQuote']?.toString() ?? '';
            final imageUrl = t['imageUrl']?.toString() ?? t['thumbnailUrl']?.toString() ?? '';
            final videoUrl = t['videoUrl']?.toString() ?? t['mediaUrl']?.toString() ?? '';
            final isVideo = videoUrl.isNotEmpty || (t['type']?.toString().toLowerCase() == 'video');

            loadedItems.add(
              StatusItem(
                id: id,
                title: title,
                category: category,
                type: isVideo ? StatusType.video : (quote.isNotEmpty ? StatusType.quote : StatusType.image),
                thumbnailUrl: imageUrl.isNotEmpty
                    ? (imageUrl.startsWith('http') ? imageUrl : '${ApiService.baseUrl}$imageUrl')
                    : 'https://images.unsplash.com/photo-1518173946687-a4c8a383392e?q=80&w=400',
                mediaUrl: videoUrl.isNotEmpty
                    ? (videoUrl.startsWith('http') ? videoUrl : '${ApiService.baseUrl}$videoUrl')
                    : imageUrl,
                textQuote: quote,
                createdAt: DateTime.tryParse(t['createdAt']?.toString() ?? '') ?? DateTime.now(),
              ),
            );
          }
        }

        _statuses.clear();
        _statuses.addAll(loadedItems);
        notifyListeners();
      }
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setTypeFilter(StatusType? type) {
    _selectedType = type;
    notifyListeners();
  }

  void toggleTrendingFilter() {
    _showTrendingOnly = !_showTrendingOnly;
    notifyListeners();
  }

  void toggleFeaturedFilter() {
    _showFeaturedOnly = !_showFeaturedOnly;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _selectedType = null;
    _showTrendingOnly = false;
    _showFeaturedOnly = false;
    notifyListeners();
  }

  // Official System Categories
  final List<StatusCategory> _categories = [
    StatusCategory(
      id: 'cat_1',
      name: 'Love & Romantic',
      icon: Icons.favorite_rounded,
      color: const Color(0xFFEC4899),
      itemCount: 0,
      isTrending: true,
    ),
    StatusCategory(
      id: 'cat_2',
      name: 'Attitude & Swag',
      icon: Icons.local_fire_department_rounded,
      color: const Color(0xFFF97316),
      itemCount: 0,
      isTrending: true,
    ),
    StatusCategory(
      id: 'cat_3',
      name: 'Sad & Broken',
      icon: Icons.water_drop_rounded,
      color: const Color(0xFF3B82F6),
      itemCount: 0,
    ),
    StatusCategory(
      id: 'cat_4',
      name: 'Motivation & Quotes',
      icon: Icons.lightbulb_rounded,
      color: const Color(0xFF10B981),
      itemCount: 0,
    ),
    StatusCategory(
      id: 'cat_5',
      name: 'Festive & Religious',
      icon: Icons.wb_sunny_rounded,
      color: const Color(0xFF8B5CF6),
      itemCount: 0,
    ),
    StatusCategory(
      id: 'cat_6',
      name: 'Funny & Memes',
      icon: Icons.emoji_emotions_rounded,
      color: const Color(0xFFEAB308),
      itemCount: 0,
    ),
    StatusCategory(
      id: 'cat_7',
      name: 'Politics',
      icon: Icons.how_to_vote_rounded,
      color: const Color(0xFF3F51B5),
      itemCount: 0,
      isTrending: true,
    ),
    StatusCategory(
      id: 'cat_8',
      name: 'New Year',
      icon: Icons.celebration_rounded,
      color: const Color(0xFFD97706),
      itemCount: 0,
      isTrending: true,
    ),
  ];

  List<StatusCategory> get categories => List.unmodifiable(_categories);

  // Statuses list (Loaded exclusively from Live REST API)
  final List<StatusItem> _statuses = [];

  List<StatusItem> get statuses => List.unmodifiable(_statuses);

  // Filtered statuses
  List<StatusItem> get filteredStatuses {
    return _statuses.where((item) {
      if (item.approvalStatus != ApprovalStatus.approved) return false;

      if (_searchQuery.isNotEmpty) {
        final matchesTitle = item.title.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesCategory = item.category.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesQuote = item.textQuote.toLowerCase().contains(_searchQuery.toLowerCase());
        if (!matchesTitle && !matchesCategory && !matchesQuote) return false;
      }

      if (_selectedCategory != 'All' && item.category != _selectedCategory) {
        return false;
      }

      if (_selectedType != null && item.type != _selectedType) {
        return false;
      }

      if (_showTrendingOnly && !item.isTrending) {
        return false;
      }

      if (_showFeaturedOnly && !item.isFeatured) {
        return false;
      }

      return true;
    }).toList();
  }

  // Pending Approvals (User uploads pending review)
  List<StatusItem> get pendingStatuses {
    return _statuses.where((item) => item.approvalStatus == ApprovalStatus.pending).toList();
  }

  // Reports (User flagged content reports)
  final List<UserReport> _reports = [];

  List<UserReport> get reports => List.unmodifiable(_reports);

  // Stats calculation dynamically from Live API
  DashboardStats get stats {
    final approved = _statuses.where((s) => s.approvalStatus == ApprovalStatus.approved);
    int views = 0;
    int downloads = 0;

    for (var s in approved) {
      views += s.viewsCount;
      downloads += s.downloadsCount;
    }

    final totalUsersCount = _liveServerStats?['totalUsers'] ?? 0;
    final verifiedUsersCount = _liveServerStats?['verifiedUsers'] ?? 0;
    final premiumUsersCount = _liveServerStats?['premiumUsers'] ?? 0;
    final blockedUsersCount = _liveServerStats?['blockedUsers'] ?? 0;
    final totalLoginsCount = _liveServerStats?['totalLogins'] ?? 0;
    final totalTemplatesCount = _liveServerStats?['totalTemplates'] ?? approved.length;
    final totalLikesCount = _liveServerStats?['totalLikes'] ?? 0;
    final totalCompetitionsCount = _liveServerStats?['totalCompetitions'] ?? 0;

    return DashboardStats(
      totalStatuses: totalTemplatesCount is int ? totalTemplatesCount : approved.length,
      pendingApprovals: pendingStatuses.length,
      totalDownloads: downloads,
      activeUsers: totalUsersCount is int ? totalUsersCount : 0,
      totalViews: views > 0 ? views : totalLikesCount,
      storageUsedGb: 0.0,
      totalUsers: totalUsersCount is int ? totalUsersCount : 0,
      verifiedUsers: verifiedUsersCount is int ? verifiedUsersCount : 0,
      premiumUsers: premiumUsersCount is int ? premiumUsersCount : 0,
      blockedUsers: blockedUsersCount is int ? blockedUsersCount : 0,
      totalLogins: totalLoginsCount is int ? totalLoginsCount : 0,
      totalTemplates: totalTemplatesCount is int ? totalTemplatesCount : approved.length,
      totalLikes: totalLikesCount is int ? totalLikesCount : 0,
      totalCompetitions: totalCompetitionsCount is int ? totalCompetitionsCount : 0,
    );
  }

  // CRUD Operations
  void addStatus(StatusItem newItem) {
    _statuses.insert(0, newItem);
    // Refresh templates from live server if authenticated
    if (ApiService.isAuthenticated) {
      fetchLiveTemplates();
    }
    // Update category item count
    final index = _categories.indexWhere((c) => c.name == newItem.category);
    if (index != -1) {
      _categories[index].itemCount++;
    }
    notifyListeners();
  }

  void editStatus(StatusItem updatedItem) {
    final index = _statuses.indexWhere((s) => s.id == updatedItem.id);
    if (index != -1) {
      _statuses[index] = updatedItem;
      notifyListeners();
    }
  }

  Future<bool> deleteStatus(String id) async {
    final itemIndex = _statuses.indexWhere((s) => s.id == id);
    if (itemIndex != -1) {
      final item = _statuses[itemIndex];
      _statuses.removeAt(itemIndex);
      final catIndex = _categories.indexWhere((c) => c.name == item.category);
      if (catIndex != -1 && _categories[catIndex].itemCount > 0) {
        _categories[catIndex].itemCount--;
      }
      notifyListeners();
    }

    if (ApiService.isAuthenticated) {
      final res = await ApiService.deleteTemplate(id);
      await fetchLiveTemplates();
      await fetchLiveStats();
      return res['success'] == true;
    }

    return true;
  }

  void toggleTrending(String id) {
    final index = _statuses.indexWhere((s) => s.id == id);
    if (index != -1) {
      _statuses[index].isTrending = !_statuses[index].isTrending;
      notifyListeners();
    }
  }

  void toggleFeatured(String id) {
    final index = _statuses.indexWhere((s) => s.id == id);
    if (index != -1) {
      _statuses[index].isFeatured = !_statuses[index].isFeatured;
      notifyListeners();
    }
  }

  void approveStatus(String id) {
    final index = _statuses.indexWhere((s) => s.id == id);
    if (index != -1) {
      _statuses[index].approvalStatus = ApprovalStatus.approved;
      notifyListeners();
    }
  }

  void rejectStatus(String id) {
    final index = _statuses.indexWhere((s) => s.id == id);
    if (index != -1) {
      _statuses[index].approvalStatus = ApprovalStatus.rejected;
      notifyListeners();
    }
  }

  void addCategory(StatusCategory category) {
    _categories.add(category);
    notifyListeners();
  }

  void deleteCategory(String id) {
    _categories.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  void resolveReport(String reportId) {
    final index = _reports.indexWhere((r) => r.id == reportId);
    if (index != -1) {
      _reports[index].isResolved = true;
      notifyListeners();
    }
  }
}
