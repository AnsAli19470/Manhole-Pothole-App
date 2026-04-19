import 'package:flutter/material.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../models/report.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';

class TrackTab extends StatefulWidget {
  const TrackTab({super.key});

  @override
  State<TrackTab> createState() => _TrackTabState();
}

class _TrackTabState extends State<TrackTab> {
  bool _activeOnly = false;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final reportProvider = Provider.of<ReportProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final userReports = reportProvider.getUserReportsByUid(
      authProvider.currentUser?.id,
      authProvider.currentUser?.fullName,
    );

    final filteredReports = _activeOnly
        ? userReports.where((r) => r.status != ReportStatus.resolved).toList()
        : userReports;

    final bottomPadding =
        MediaQuery.of(context).viewPadding.bottom +
        kBottomNavigationBarHeight +
        90 + // Space for FAB (centerDocked)
        24;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryGreen,
        automaticallyImplyLeading: false,
        title: Text(
          localizations.translate('track_issues'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () => setState(() => _activeOnly = false),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: !_activeOnly
                            ? AppTheme.primaryGreen
                            : Colors.white,
                        foregroundColor: !_activeOnly
                            ? Colors.white
                            : AppTheme.primaryGreen,
                        side: BorderSide(
                          color: const Color(0xFFDDE5E7),
                          width: _activeOnly ? 1.2 : 0,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(localizations.translate('all_reports')),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () => setState(() => _activeOnly = true),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _activeOnly
                            ? Colors.white
                            : AppTheme.primaryGreen,
                        backgroundColor: _activeOnly
                            ? AppTheme.primaryGreen
                            : Colors.white,
                        side: const BorderSide(
                          color: Color(0xFFDDE5E7),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(localizations.translate('active_only')),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: _buildReportsList(
                filteredReports,
                localizations,
                userReports.isNotEmpty,
                _activeOnly,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportsList(
    List<Report> reports,
    AppLocalizations localizations,
    bool userHasAnyReports,
    bool activeFilterOn,
  ) {
    if (reports.isEmpty) {
      final message = userHasAnyReports && activeFilterOn
          ? localizations.translate('no_active_reports')
          : localizations.translate('no_reports_yet');
      return Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final report = reports[index];

        final shortId = report.id.length > 8
            ? report.id.substring(report.id.length - 8)
            : report.id;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFDDE5E7), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.all(12),
          child: Directionality(
            // Force LTR layout for consistent display in EN/AR
            textDirection: TextDirection.ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildReportImage(report.imageUrl),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.translate(report.title),
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.start,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppTheme.primaryGreen,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 14,
                            color: AppTheme.primaryGreen,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              localizations.translate(report.location),
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.start,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${localizations.translate('Report')} #$shortId',
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 16,
                            color: AppTheme.primaryGreen,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '0',
                            style: TextStyle(
                              color: AppTheme.primaryGreen,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: const Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDateTime(report.date),
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _buildStatusChip(report.status, localizations),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusChip(ReportStatus status, AppLocalizations localizations) {
    // The mock uses a yellow "Pending" pill. Keep others sensible.
    switch (status) {
      case ReportStatus.pending:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3CD),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFC107),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                localizations.translate('pending'),
                style: const TextStyle(
                  color: Color(0xFFB45309),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      case ReportStatus.accepted:
        return _simplePill(
          localizations.translate('accepted'),
          AppTheme.primaryGreen.withOpacity(0.10),
          AppTheme.primaryGreen,
        );
      case ReportStatus.resolved:
        return _simplePill(
          localizations.translate('resolved'),
          AppTheme.primaryGreen.withOpacity(0.10),
          AppTheme.primaryGreen,
        );
      case ReportStatus.rejected:
        return _simplePill(
          localizations.translate('rejected'),
          Colors.red.withOpacity(0.10),
          Colors.red,
        );
    }
  }

  Widget _simplePill(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildReportImage(String imageUrl) {
    if (imageUrl.isEmpty) {
      return Container(
        width: 78,
        height: 78,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.image, color: Color(0xFF94A3B8)),
      );
    }
    final isNetwork =
        imageUrl.startsWith('http://') || imageUrl.startsWith('https://');
    if (isNetwork) {
      return Image.network(
        imageUrl,
        width: 78,
        height: 78,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 78,
            height: 78,
            color: const Color(0xFFF1F5F9),
            child: const Icon(Icons.image, color: Color(0xFF94A3B8)),
          );
        },
      );
    }

    final file = File(imageUrl);
    if (file.existsSync()) {
      return Image.file(file, width: 78, height: 78, fit: BoxFit.cover);
    }

    return Container(
      width: 78,
      height: 78,
      color: const Color(0xFFF1F5F9),
      child: const Icon(Icons.image, color: Color(0xFF94A3B8)),
    );
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  String _formatDateTime(DateTime dt) {
    final y = dt.year.toString();
    final m = _two(dt.month);
    final d = _two(dt.day);
    final hh = _two(dt.hour);
    final mm = _two(dt.minute);
    return '$y/$m/$d - $hh:$mm';
  }
}
