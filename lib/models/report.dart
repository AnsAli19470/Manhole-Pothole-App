class Report {
  final String id;
  final String title;
  final String description;
  final String location;
  final String imageUrl;
  final DateTime date;
  final ReportStatus status;
  final String reportedBy;
  final String? aiConfidence;
  final String issueType;

  Report({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.imageUrl,
    required this.date,
    required this.status,
    required this.reportedBy,
    this.aiConfidence,
    required this.issueType,
  });

  Report copyWith({
    String? id,
    String? title,
    String? description,
    String? location,
    String? imageUrl,
    DateTime? date,
    ReportStatus? status,
    String? reportedBy,
    String? aiConfidence,
    String? issueType,
  }) {
    return Report(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      date: date ?? this.date,
      status: status ?? this.status,
      reportedBy: reportedBy ?? this.reportedBy,
      aiConfidence: aiConfidence ?? this.aiConfidence,
      issueType: issueType ?? this.issueType,
    );
  }
}

enum ReportStatus {
  pending,
  accepted,
  rejected,
  resolved,
}
