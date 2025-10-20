import 'package:intl/intl.dart';

enum JobPlatform {
  foundit('Foundit.my'),
  jobstreet('JobStreet'),
  linkedin('LinkedIn');

  final String displayName;
  const JobPlatform(this.displayName);
}

class CVRecord {
  final String id;
  final JobPlatform platform;
  final String applicationName;
  final bool isModified;
  final bool isSent;
  final DateTime? modifiedDate;
  final DateTime? sentDate;
  final String nextFollowUp;
  final String? notes;

  CVRecord({
    required this.id,
    required this.platform,
    required this.applicationName,
    this.isModified = false,
    this.isSent = false,
    this.modifiedDate,
    this.sentDate,
    required this.nextFollowUp,
    this.notes,
  });

  String get formattedModifiedDate {
    if (modifiedDate == null) return 'Not modified';
    return DateFormat('MMM dd, yyyy').format(modifiedDate!);
  }

  String get formattedSentDate {
    if (sentDate == null) return 'Not sent';
    return DateFormat('MMM dd, yyyy').format(sentDate!);
  }

  String get statusSummary {
    if (isSent) return 'CV Sent';
    if (isModified) return 'CV Modified';
    return 'Draft';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'platform': platform.name,
      'applicationName': applicationName,
      'isModified': isModified,
      'isSent': isSent,
      'modifiedDate': modifiedDate?.toIso8601String(),
      'sentDate': sentDate?.toIso8601String(),
      'nextFollowUp': nextFollowUp,
      'notes': notes,
    };
  }

  factory CVRecord.fromJson(Map<String, dynamic> json) {
    return CVRecord(
      id: json['id'] ?? '',
      platform: JobPlatform.values.firstWhere(
        (p) => p.name == json['platform'],
        orElse: () => JobPlatform.foundit,
      ),
      applicationName: json['applicationName'] ?? '',
      isModified: json['isModified'] ?? false,
      isSent: json['isSent'] ?? false,
      modifiedDate: json['modifiedDate'] != null
          ? DateTime.parse(json['modifiedDate'])
          : null,
      sentDate: json['sentDate'] != null
          ? DateTime.parse(json['sentDate'])
          : null,
      nextFollowUp: json['nextFollowUp'] ?? '',
      notes: json['notes'],
    );
  }

  CVRecord copyWith({
    String? id,
    JobPlatform? platform,
    String? applicationName,
    bool? isModified,
    bool? isSent,
    DateTime? modifiedDate,
    DateTime? sentDate,
    String? nextFollowUp,
    String? notes,
  }) {
    return CVRecord(
      id: id ?? this.id,
      platform: platform ?? this.platform,
      applicationName: applicationName ?? this.applicationName,
      isModified: isModified ?? this.isModified,
      isSent: isSent ?? this.isSent,
      modifiedDate: modifiedDate ?? this.modifiedDate,
      sentDate: sentDate ?? this.sentDate,
      nextFollowUp: nextFollowUp ?? this.nextFollowUp,
      notes: notes ?? this.notes,
    );
  }
}
