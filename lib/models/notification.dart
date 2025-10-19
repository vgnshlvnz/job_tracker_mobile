class JobNotification {
  final int? id;
  final int? applicationId;
  final String message;
  final String notificationType;
  final String scheduledDate;
  final String priority;
  final String status;
  final String? createdAt;
  final String? removedAt;
  final String? removalReason;
  final int telegramSent;

  // Joined fields from application
  final String? companyName;
  final String? positionOffered;
  final String? applicationType;
  final String? applicationDate;

  JobNotification({
    this.id,
    this.applicationId,
    required this.message,
    this.notificationType = 'follow_up',
    required this.scheduledDate,
    this.priority = 'medium',
    this.status = 'pending',
    this.createdAt,
    this.removedAt,
    this.removalReason,
    this.telegramSent = 0,
    this.companyName,
    this.positionOffered,
    this.applicationType,
    this.applicationDate,
  });

  // Create JobNotification from JSON
  factory JobNotification.fromJson(Map<String, dynamic> json) {
    return JobNotification(
      id: json['id'],
      applicationId: json['application_id'],
      message: json['message'] ?? '',
      notificationType: json['notification_type'] ?? 'follow_up',
      scheduledDate: json['scheduled_date'] ?? '',
      priority: json['priority'] ?? 'medium',
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'],
      removedAt: json['removed_at'],
      removalReason: json['removal_reason'],
      telegramSent: json['telegram_sent'] ?? 0,
      companyName: json['company_name'],
      positionOffered: json['position_offered'],
      applicationType: json['application_type'],
      applicationDate: json['application_date'],
    );
  }

  // Convert JobNotification to JSON
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (applicationId != null) 'application_id': applicationId,
      'message': message,
      'notification_type': notificationType,
      'scheduled_date': scheduledDate,
      'priority': priority,
      'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (removedAt != null) 'removed_at': removedAt,
      if (removalReason != null) 'removal_reason': removalReason,
      'telegram_sent': telegramSent,
      if (companyName != null) 'company_name': companyName,
      if (positionOffered != null) 'position_offered': positionOffered,
      if (applicationType != null) 'application_type': applicationType,
      if (applicationDate != null) 'application_date': applicationDate,
    };
  }

  // Create a copy with updated fields
  JobNotification copyWith({
    int? id,
    int? applicationId,
    String? message,
    String? notificationType,
    String? scheduledDate,
    String? priority,
    String? status,
    String? createdAt,
    String? removedAt,
    String? removalReason,
    int? telegramSent,
    String? companyName,
    String? positionOffered,
    String? applicationType,
    String? applicationDate,
  }) {
    return JobNotification(
      id: id ?? this.id,
      applicationId: applicationId ?? this.applicationId,
      message: message ?? this.message,
      notificationType: notificationType ?? this.notificationType,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      removedAt: removedAt ?? this.removedAt,
      removalReason: removalReason ?? this.removalReason,
      telegramSent: telegramSent ?? this.telegramSent,
      companyName: companyName ?? this.companyName,
      positionOffered: positionOffered ?? this.positionOffered,
      applicationType: applicationType ?? this.applicationType,
      applicationDate: applicationDate ?? this.applicationDate,
    );
  }

  // Check if notification is overdue
  bool isOverdue() {
    try {
      final scheduled = DateTime.parse(scheduledDate);
      return scheduled.isBefore(DateTime.now()) && status == 'pending';
    } catch (e) {
      return false;
    }
  }

  // Get days until/since scheduled date
  int daysUntilScheduled() {
    try {
      final scheduled = DateTime.parse(scheduledDate);
      final now = DateTime.now();
      final difference = scheduled.difference(now);
      return difference.inDays;
    } catch (e) {
      return 0;
    }
  }

  // Format for display
  String get displayTitle {
    if (companyName != null && companyName!.isNotEmpty) {
      return '$companyName: $message';
    }
    return message;
  }

  @override
  String toString() {
    return 'JobNotification(id: $id, message: $message, scheduled: $scheduledDate, status: $status)';
  }
}

// Notification status constants
class NotificationStatus {
  static const String pending = 'pending';
  static const String completed = 'completed';
  static const String expired = 'expired';
  static const String removed = 'removed';
  static const String snoozed = 'snoozed';
}

// Notification priority constants
class NotificationPriority {
  static const String low = 'low';
  static const String medium = 'medium';
  static const String high = 'high';
  static const String urgent = 'urgent';
}

// Notification counts model
class NotificationCounts {
  final int upcoming;
  final int expired;
  final int removed;
  final int total;

  NotificationCounts({
    required this.upcoming,
    required this.expired,
    required this.removed,
    required this.total,
  });

  factory NotificationCounts.fromJson(Map<String, dynamic> json) {
    return NotificationCounts(
      upcoming: json['upcoming'] ?? 0,
      expired: json['expired'] ?? 0,
      removed: json['removed'] ?? 0,
      total: json['total'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'upcoming': upcoming,
      'expired': expired,
      'removed': removed,
      'total': total,
    };
  }
}
