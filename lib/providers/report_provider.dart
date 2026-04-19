import 'package:flutter/material.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/report.dart';
import '../data/mock_data.dart';
import '../utils/tflite_classifier.dart';

class ReportProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _reportsSub;

  final List<Report> _reports = [];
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

  ReportProvider() {
    // Start with mock data for offline UI, then override when Firestore is available.
    _reports.addAll(mockReports);
    _listenToReports();
  }

  void _listenToReports() {
    _reportsSub?.cancel();
    _reportsSub = _firestore
        .collection('reports')
        .orderBy('date', descending: true)
        .snapshots()
        .listen(
      (snap) {
        _reports
          ..clear()
          ..addAll(
            snap.docs.map((d) => Report.fromFirestore(id: d.id, data: d.data())),
          );
        notifyListeners();
      },
      onError: (_) {
        // Keep showing local mock data if Firestore is blocked/unavailable.
      },
    );
  }

  int get totalReports => _reports.length;
  int get pendingCount => pendingReports.length;
  int get resolvedCount => resolvedReports.length;

  List<Report> getUserReports(String userId) {
    return _reports.where((r) => r.reportedBy == userId).toList();
  }

  /// Citizen's own reports: prefer [reportedByUid] == [uid]; if a document has no
  /// uid (legacy/mock), match [reportedBy] to [fullName].
  List<Report> getUserReportsByUid(String? uid, [String? fullName]) {
    if (uid == null || uid.isEmpty) return const [];
    final name = fullName?.trim();
    return _reports.where((r) {
      final storedUid = r.reportedByUid;
      final hasStoredUid =
          storedUid != null && storedUid.isNotEmpty;
      if (hasStoredUid) return storedUid == uid;
      if (name != null && name.isNotEmpty && r.reportedBy == name) {
        return true;
      }
      return false;
    }).toList();
  }

  Future<String?> analyzeImage(String imagePath) async {
    _isAnalyzing = true;
    notifyListeners();

    try {
      final result = await TFLiteClassifier.instance.classifyImagePath(imagePath);
      return '${result.label}|${result.scorePercent}';
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }

  Future<void> addReport(Report report) async {
    // Persist to Firestore, and let the realtime listener update local list.
    await _firestore.collection('reports').doc(report.id).set(
          report.toFirestoreMap(),
          SetOptions(merge: true),
        );
  }

  Future<void> updateReportStatus(String reportId, ReportStatus status) async {
    await _firestore.collection('reports').doc(reportId).set(
      {'status': status.name},
      SetOptions(merge: true),
    );
  }

  Map<String, int> getIssueTypeStats() {
    final Map<String, int> stats = {};
    for (var report in _reports) {
      stats[report.issueType] = (stats[report.issueType] ?? 0) + 1;
    }
    return stats;
  }

  @override
  void dispose() {
    _reportsSub?.cancel();
    super.dispose();
  }
}
