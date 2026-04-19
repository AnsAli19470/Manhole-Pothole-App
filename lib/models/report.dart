class Report {
  final String id;
  final String title;
  final String description;
  final String location;
  final String imageUrl;
  final DateTime date;
  final ReportStatus status;
  final String reportedBy;
  final String? reportedByUid;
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
    this.reportedByUid,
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
    String? reportedByUid,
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
      reportedByUid: reportedByUid ?? this.reportedByUid,
      aiConfidence: aiConfidence ?? this.aiConfidence,
      issueType: issueType ?? this.issueType,
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'title': title,
      'description': description,
      'location': location,
      'imageUrl': imageUrl,
      'date': date,
      'status': status.name,
      'reportedBy': reportedBy,
      'reportedByUid': reportedByUid,
      'aiConfidence': aiConfidence,
      'issueType': issueType,
    };
  }

  static Report fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    final statusStr = (data['status'] as String?) ?? 'pending';
    final status = ReportStatus.values.firstWhere(
      (s) => s.name == statusStr,
      orElse: () => ReportStatus.pending,
    );

    final dateValue = data['date'];
    DateTime parsedDate;
    if (dateValue is DateTime) {
      parsedDate = dateValue;
    } else if (dateValue is Map && dateValue.containsKey('_seconds')) {
      // Defensive: older timestamp formats in some environments.
      final seconds = (dateValue['_seconds'] as num).toInt();
      parsedDate = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
    } else {
      // cloud_firestore Timestamp has `toDate()` but we avoid importing here.
      try {
        // ignore: avoid_dynamic_calls
        parsedDate = dateValue.toDate() as DateTime;
      } catch (_) {
        parsedDate = DateTime.now();
      }
    }

    return Report(
      id: id,
      title: (data['title'] as String?) ?? 'Reported Issue',
      description: (data['description'] as String?) ?? '',
      location: (data['location'] as String?) ?? '',
      imageUrl: (data['imageUrl'] as String?) ?? '',
      date: parsedDate,
      status: status,
      reportedBy: (data['reportedBy'] as String?) ?? 'Unknown',
      reportedByUid: data['reportedByUid'] as String?,
      aiConfidence: data['aiConfidence'] as String?,
      issueType: (data['issueType'] as String?) ?? 'Unknown',
    );
  }
}

enum ReportStatus {
  pending,
  accepted,
  rejected,
  resolved,
}
