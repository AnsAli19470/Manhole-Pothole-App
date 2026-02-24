import 'package:flutter/material.dart';
import '../models/report.dart';
import '../data/mock_data.dart';

class ReportProvider extends ChangeNotifier {
  final List<Report> _reports = List.from(mockReports);
  bool _isAnalyzing = false;

  List<Report> get reports => _reports;
  List<Report> get pendingReports => 
      _reports.where((r) => r.status == ReportStatus.pending).toList();
  List<Report> get acceptedReports => 
      _reports.where((r) => r.status == ReportStatus.accepted).toList();
  List<Report> get resolvedReports => 
      _reports.where((r) => r.status == ReportStatus.resolved).toList();
  List<Report> get rejectedReports => 
      _reports.where((r) => r.status == ReportStatus.rejected).toList();
  bool get isAnalyzing => _isAnalyzing;

  int get totalReports => _reports.length;
  int get pendingCount => pendingReports.length;
  int get resolvedCount => resolvedReports.length;

  List<Report> getUserReports(String userId) {
    return _reports.where((r) => r.reportedBy == userId).toList();
  }

  Future<String?> analyzeImage(String imagePath) async {
    _isAnalyzing = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2)); // Simulate AI analysis

    _isAnalyzing = false;
    notifyListeners();

    // Simulate AI detection
    final issueTypes = ['Pothole', 'Street Light', 'Garbage', 'Sidewalk', 'Traffic Sign'];
    final randomType = issueTypes[DateTime.now().millisecond % issueTypes.length];
    final confidence = (85 + (DateTime.now().millisecond % 15)).toString();

    return '$randomType|$confidence';
  }

  void addReport(Report report) {
    _reports.insert(0, report);
    notifyListeners();
  }

  void updateReportStatus(String reportId, ReportStatus status) {
    final index = _reports.indexWhere((r) => r.id == reportId);
    if (index != -1) {
      _reports[index] = _reports[index].copyWith(status: status);
      notifyListeners();
    }
  }

  Map<String, int> getIssueTypeStats() {
    final Map<String, int> stats = {};
    for (var report in _reports) {
      stats[report.issueType] = (stats[report.issueType] ?? 0) + 1;
    }
    return stats;
  }
}
