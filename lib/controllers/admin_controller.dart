import 'package:flutter/material.dart';
import '../models/status_models.dart';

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

  // Categories list
  final List<StatusCategory> _categories = [
    StatusCategory(
      id: 'cat_1',
      name: 'Love & Romantic',
      icon: Icons.favorite_rounded,
      color: const Color(0xFFEC4899),
      itemCount: 142,
      isTrending: true,
    ),
    StatusCategory(
      id: 'cat_2',
      name: 'Attitude & Swag',
      icon: Icons.local_fire_department_rounded,
      color: const Color(0xFFF97316),
      itemCount: 98,
      isTrending: true,
    ),
    StatusCategory(
      id: 'cat_3',
      name: 'Sad & Broken',
      icon: Icons.water_drop_rounded,
      color: const Color(0xFF3B82F6),
      itemCount: 86,
    ),
    StatusCategory(
      id: 'cat_4',
      name: 'Motivation & Quotes',
      icon: Icons.lightbulb_rounded,
      color: const Color(0xFF10B981),
      itemCount: 110,
    ),
    StatusCategory(
      id: 'cat_5',
      name: 'Festive & Religious',
      icon: Icons.wb_sunny_rounded,
      color: const Color(0xFF8B5CF6),
      itemCount: 65,
    ),
    StatusCategory(
      id: 'cat_6',
      name: 'Funny & Memes',
      icon: Icons.emoji_emotions_rounded,
      color: const Color(0xFFEAB308),
      itemCount: 74,
    ),
  ];

  List<StatusCategory> get categories => List.unmodifiable(_categories);

  // Statuses list
  final List<StatusItem> _statuses = [
    StatusItem(
      id: 'st_1',
      title: 'Romantic Sunset Vibes Video',
      category: 'Love & Romantic',
      type: StatusType.video,
      thumbnailUrl: 'https://images.unsplash.com/photo-1518173946687-a4c8a383392e?q=80&w=400',
      mediaUrl: 'https://sample-videos.com/video123/mp4/720/big_buck_bunny_720p_1mb.mp4',
      viewsCount: 12540,
      downloadsCount: 4230,
      likesCount: 3120,
      isTrending: true,
      isFeatured: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    StatusItem(
      id: 'st_2',
      title: 'Never Give Up Attitude Quote',
      category: 'Motivation & Quotes',
      type: StatusType.quote,
      thumbnailUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?q=80&w=400',
      mediaUrl: '',
      textQuote: 'Difficult roads often lead to beautiful destinations. Believe in yourself.',
      viewsCount: 8900,
      downloadsCount: 2150,
      likesCount: 1940,
      isTrending: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    ),
    StatusItem(
      id: 'st_3',
      title: 'Neon Car Drift Status HD',
      category: 'Attitude & Swag',
      type: StatusType.video,
      thumbnailUrl: 'https://images.unsplash.com/photo-1503376780353-7e6692767b70?q=80&w=400',
      mediaUrl: '',
      viewsCount: 24500,
      downloadsCount: 9800,
      likesCount: 7600,
      isTrending: true,
      isFeatured: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    StatusItem(
      id: 'st_4',
      title: 'Monsoon Rain & Coffee Image',
      category: 'Sad & Broken',
      type: StatusType.image,
      thumbnailUrl: 'https://images.unsplash.com/photo-1515694346937-94d85e41e6f0?q=80&w=400',
      mediaUrl: 'https://images.unsplash.com/photo-1515694346937-94d85e41e6f0?q=80&w=800',
      viewsCount: 6400,
      downloadsCount: 1820,
      likesCount: 1200,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    StatusItem(
      id: 'st_5',
      title: 'Festival Celebration Wishes',
      category: 'Festive & Religious',
      type: StatusType.image,
      thumbnailUrl: 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?q=80&w=400',
      mediaUrl: '',
      viewsCount: 15300,
      downloadsCount: 6100,
      likesCount: 4800,
      isFeatured: true,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    StatusItem(
      id: 'st_6',
      title: 'User Upload - Acoustic Guitar Solo',
      category: 'Love & Romantic',
      type: StatusType.video,
      thumbnailUrl: 'https://images.unsplash.com/photo-1510915361894-db8b60106cb1?q=80&w=400',
      mediaUrl: '',
      viewsCount: 450,
      downloadsCount: 89,
      likesCount: 64,
      approvalStatus: ApprovalStatus.pending,
      uploaderName: 'User_Rohan99',
      createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
    ),
    StatusItem(
      id: 'st_7',
      title: 'User Upload - Royal Bullet Ride',
      category: 'Attitude & Swag',
      type: StatusType.video,
      thumbnailUrl: 'https://images.unsplash.com/photo-1558981806-ec527fa84c39?q=80&w=400',
      mediaUrl: '',
      viewsCount: 120,
      downloadsCount: 15,
      likesCount: 22,
      approvalStatus: ApprovalStatus.pending,
      uploaderName: 'SwagKing_21',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ];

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

  // Pending Approvals
  List<StatusItem> get pendingStatuses {
    return _statuses.where((item) => item.approvalStatus == ApprovalStatus.pending).toList();
  }

  // Reports
  final List<UserReport> _reports = [
    UserReport(
      id: 'rep_1',
      statusId: 'st_4',
      statusTitle: 'Monsoon Rain & Coffee Image',
      reportedBy: 'Rahul_S',
      reason: 'Low quality resolution image',
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    UserReport(
      id: 'rep_2',
      statusId: 'st_3',
      statusTitle: 'Neon Car Drift Status HD',
      reportedBy: 'Karan_V',
      reason: 'Copyright audio track match',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  List<UserReport> get reports => List.unmodifiable(_reports);

  // Stats calculation
  DashboardStats get stats {
    final approved = _statuses.where((s) => s.approvalStatus == ApprovalStatus.approved);
    int views = 0;
    int downloads = 0;

    for (var s in approved) {
      views += s.viewsCount;
      downloads += s.downloadsCount;
    }

    return DashboardStats(
      totalStatuses: approved.length,
      pendingApprovals: pendingStatuses.length,
      totalDownloads: downloads > 0 ? downloads : 24390,
      activeUsers: 14850,
      totalViews: views > 0 ? views : 68240,
      storageUsedGb: 14.8,
    );
  }

  // CRUD Operations
  void addStatus(StatusItem newItem) {
    _statuses.insert(0, newItem);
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

  void deleteStatus(String id) {
    final item = _statuses.firstWhere((s) => s.id == id, orElse: () => _statuses.first);
    _statuses.removeWhere((s) => s.id == id);
    final catIndex = _categories.indexWhere((c) => c.name == item.category);
    if (catIndex != -1 && _categories[catIndex].itemCount > 0) {
      _categories[catIndex].itemCount--;
    }
    notifyListeners();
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
