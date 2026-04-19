import '../models/report.dart';

/// Date range + status filters for authority analytics and PDF export.
class ReportAnalyticsFilters {
  ReportAnalyticsFilters._();

  /// Inclusive local date window matching [filterDateRange] (end = today 23:59:59).
  /// `null` for [all_time] or unknown keys (treated as no date filter).
  static ({DateTime start, DateTime end})? currentFilterBounds(
    String rangeKey,
  ) {
    if (rangeKey == 'all_time') return null;
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    late DateTime start;
    switch (rangeKey) {
      case 'this_week':
        final today = DateTime(now.year, now.month, now.day);
        // Monday = 1 .. Sunday = 7
        start = today.subtract(Duration(days: now.weekday - 1));
        break;
      case 'this_month':
        start = DateTime(now.year, now.month, 1);
        break;
      case 'this_year':
        start = DateTime(now.year, 1, 1);
        break;
      default:
        return null;
    }
    return (start: start, end: end);
  }

  static List<Report> filterDateRange(List<Report> reports, String rangeKey) {
    final bounds = currentFilterBounds(rangeKey);
    if (bounds == null) return List<Report>.from(reports);
    final start = bounds.start;
    final end = bounds.end;
    return reports.where((r) {
      final d = r.date;
      return !d.isBefore(start) && !d.isAfter(end);
    }).toList();
  }

  static List<Report> filterStatus(List<Report> reports, String statusKey) {
    switch (statusKey) {
      case 'pending':
        return reports
            .where((r) => r.status == ReportStatus.pending)
            .toList();
      case 'accepted':
        return reports
            .where((r) => r.status == ReportStatus.accepted)
            .toList();
      case 'resolved':
        return reports
            .where((r) => r.status == ReportStatus.resolved)
            .toList();
      case 'rejected':
        return reports
            .where((r) => r.status == ReportStatus.rejected)
            .toList();
      case 'all':
      default:
        return List<Report>.from(reports);
    }
  }
}
