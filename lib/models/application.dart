class Application {
  final int? id;
  final String applicationType;
  final String? contactName;
  final String? contactNumber;
  final String? contactMethod;
  final String? detailsRequested;
  final String? detailsProvided;
  final String? companyName;
  final String? positionOffered;
  final String? salaryOffered;
  final String? jobDescription;
  final String? roles;
  final String? applicationDate;
  final String? cvFilename;
  final String? submissionDetails;
  final String? requestorCompany;
  final String? skillSets;
  final String status;
  final Map<String, dynamic>? customFields;
  final String? createdAt;
  final int? notificationCount;
  final bool? hasOverdue;

  Application({
    this.id,
    required this.applicationType,
    this.contactName,
    this.contactNumber,
    this.contactMethod,
    this.detailsRequested,
    this.detailsProvided,
    this.companyName,
    this.positionOffered,
    this.salaryOffered,
    this.jobDescription,
    this.roles,
    this.applicationDate,
    this.cvFilename,
    this.submissionDetails,
    this.requestorCompany,
    this.skillSets,
    this.status = 'Applied',
    this.customFields,
    this.createdAt,
    this.notificationCount,
    this.hasOverdue,
  });

  // Create Application from JSON
  factory Application.fromJson(Map<String, dynamic> json) {
    return Application(
      id: json['id'],
      applicationType: json['application_type'] ?? '',
      contactName: json['contact_name'],
      contactNumber: json['contact_number'],
      contactMethod: json['contact_method'],
      detailsRequested: json['details_requested'],
      detailsProvided: json['details_provided'],
      companyName: json['company_name'],
      positionOffered: json['position_offered'],
      salaryOffered: json['salary_offered'],
      jobDescription: json['job_description'],
      roles: json['roles'],
      applicationDate: json['application_date'],
      cvFilename: json['cv_filename'],
      submissionDetails: json['submission_details'],
      requestorCompany: json['requestor_company'],
      skillSets: json['skill_sets'],
      status: json['status'] ?? 'Applied',
      customFields: json['custom_fields'] is Map
          ? Map<String, dynamic>.from(json['custom_fields'])
          : null,
      createdAt: json['created_at'],
      notificationCount: json['notification_count'],
      hasOverdue: json['has_overdue'],
    );
  }

  // Convert Application to JSON
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'application_type': applicationType,
      'contact_name': contactName,
      'contact_number': contactNumber,
      'contact_method': contactMethod,
      'details_requested': detailsRequested,
      'details_provided': detailsProvided,
      'company_name': companyName,
      'position_offered': positionOffered,
      'salary_offered': salaryOffered,
      'job_description': jobDescription,
      'roles': roles,
      'application_date': applicationDate,
      'cv_filename': cvFilename,
      'submission_details': submissionDetails,
      'requestor_company': requestorCompany,
      'skill_sets': skillSets,
      'status': status,
      if (customFields != null) 'custom_fields': customFields,
      if (createdAt != null) 'created_at': createdAt,
      if (notificationCount != null) 'notification_count': notificationCount,
      if (hasOverdue != null) 'has_overdue': hasOverdue,
    };
  }

  // Create a copy with updated fields
  Application copyWith({
    int? id,
    String? applicationType,
    String? contactName,
    String? contactNumber,
    String? contactMethod,
    String? detailsRequested,
    String? detailsProvided,
    String? companyName,
    String? positionOffered,
    String? salaryOffered,
    String? jobDescription,
    String? roles,
    String? applicationDate,
    String? cvFilename,
    String? submissionDetails,
    String? requestorCompany,
    String? skillSets,
    String? status,
    Map<String, dynamic>? customFields,
    String? createdAt,
    int? notificationCount,
    bool? hasOverdue,
  }) {
    return Application(
      id: id ?? this.id,
      applicationType: applicationType ?? this.applicationType,
      contactName: contactName ?? this.contactName,
      contactNumber: contactNumber ?? this.contactNumber,
      contactMethod: contactMethod ?? this.contactMethod,
      detailsRequested: detailsRequested ?? this.detailsRequested,
      detailsProvided: detailsProvided ?? this.detailsProvided,
      companyName: companyName ?? this.companyName,
      positionOffered: positionOffered ?? this.positionOffered,
      salaryOffered: salaryOffered ?? this.salaryOffered,
      jobDescription: jobDescription ?? this.jobDescription,
      roles: roles ?? this.roles,
      applicationDate: applicationDate ?? this.applicationDate,
      cvFilename: cvFilename ?? this.cvFilename,
      submissionDetails: submissionDetails ?? this.submissionDetails,
      requestorCompany: requestorCompany ?? this.requestorCompany,
      skillSets: skillSets ?? this.skillSets,
      status: status ?? this.status,
      customFields: customFields ?? this.customFields,
      createdAt: createdAt ?? this.createdAt,
      notificationCount: notificationCount ?? this.notificationCount,
      hasOverdue: hasOverdue ?? this.hasOverdue,
    );
  }

  @override
  String toString() {
    return 'Application(id: $id, company: $companyName, position: $positionOffered, status: $status)';
  }
}

// Status helper class
class ApplicationStatus {
  static const String applied = 'Applied';
  static const String underReview = 'Under Review';
  static const String inProcess = 'In Process';
  static const String interviewScheduled = 'Interview Scheduled';
  static const String interviewCompleted = 'Interview Completed';
  static const String offerReceived = 'Offer Received';
  static const String accepted = 'Accepted';
  static const String rejected = 'Rejected';
  static const String withdrawn = 'Withdrawn';
  static const String offerDeclined = 'Offer Declined';

  static List<String> get allStatuses => [
        applied,
        underReview,
        inProcess,
        interviewScheduled,
        interviewCompleted,
        offerReceived,
        accepted,
        rejected,
        withdrawn,
        offerDeclined,
      ];

  static List<String> get terminalStatuses => [
        accepted,
        rejected,
        withdrawn,
        offerDeclined,
      ];

  static bool isTerminal(String status) {
    return terminalStatuses.contains(status);
  }
}
