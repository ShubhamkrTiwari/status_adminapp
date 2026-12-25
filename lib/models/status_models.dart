import 'package:flutter/material.dart';

enum StatusType { video, image, quote }

enum ApprovalStatus { approved, pending, rejected }

class StatusItem {
  final String id;
  final String title;
  final String category;
  final StatusType type;
  final String thumbnailUrl;
  final String mediaUrl;
  final String textQuote; // For quotes
  final int viewsCount;
  final int downloadsCount;
  final int likesCount;
  bool isTrending;
  bool isFeatured;
  ApprovalStatus approvalStatus;
  final String uploaderName;
  final DateTime createdAt;

  StatusItem({
    required this.id,
    required this.title,
    required this.category,
    required this.type,
    required this.thumbnailUrl,
    required this.mediaUrl,
    this.textQuote = '',
    this.viewsCount = 0,
    this.downloadsCount = 0,
    this.likesCount = 0,
    this.isTrending = false,
    this.isFeatured = false,
    this.approvalStatus = ApprovalStatus.approved,
    this.uploaderName = 'Admin',
    required this.createdAt,
  });

  StatusItem copyWith({
    String? title,
    String? category,
    StatusType? type,
    String? thumbnailUrl,
    String? mediaUrl,
    String? textQuote,
    int? viewsCount,
    int? downloadsCount,
    int? likesCount,
    bool? isTrending,
    bool? isFeatured,
    ApprovalStatus? approvalStatus,
    String? uploaderName,
  }) {
    return StatusItem(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      type: type ?? this.type,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      textQuote: textQuote ?? this.textQuote,
      viewsCount: viewsCount ?? this.viewsCount,
      downloadsCount: downloadsCount ?? this.downloadsCount,
      likesCount: likesCount ?? this.likesCount,
      isTrending: isTrending ?? this.isTrending,
      isFeatured: isFeatured ?? this.isFeatured,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      uploaderName: uploaderName ?? this.uploaderName,
      createdAt: createdAt,
    );
  }
}

class StatusCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  int itemCount;
  bool isTrending;

  StatusCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.itemCount = 0,
    this.isTrending = false,
  });
}

class DashboardStats {
  final int totalStatuses;
  final int pendingApprovals;
  final int totalDownloads;
  final int activeUsers;
  final int totalViews;
  final double storageUsedGb;
  final int totalUsers;
  final int verifiedUsers;
  final int premiumUsers;
  final int blockedUsers;
  final int totalLogins;
  final int totalTemplates;
  final int totalLikes;
  final int totalCompetitions;

  DashboardStats({
    required this.totalStatuses,
    required this.pendingApprovals,
    required this.totalDownloads,
    required this.activeUsers,
    required this.totalViews,
    required this.storageUsedGb,
    this.totalUsers = 0,
    this.verifiedUsers = 0,
    this.premiumUsers = 0,
    this.blockedUsers = 0,
    this.totalLogins = 0,
    this.totalTemplates = 0,
    this.totalLikes = 0,
    this.totalCompetitions = 0,
  });
}

class UserReport {
  final String id;
  final String statusId;
  final String statusTitle;
  final String reportedBy;
  final String reason;
  final DateTime timestamp;
  bool isResolved;

  UserReport({
    required this.id,
    required this.statusId,
    required this.statusTitle,
    required this.reportedBy,
    required this.reason,
    required this.timestamp,
    this.isResolved = false,
  });
}
