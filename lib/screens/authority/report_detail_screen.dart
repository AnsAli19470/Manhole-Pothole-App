import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import '../../providers/report_provider.dart';
import '../../models/report.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';

class ReportDetailScreen extends StatelessWidget {
  final String reportId;

  const ReportDetailScreen({super.key, required this.reportId});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final reportProvider = Provider.of<ReportProvider>(context);
    final report = reportProvider.reports.firstWhere(
      (r) => r.id == reportId,
      orElse: () => throw Exception('Report not found'),
    );
    final baseTeal = AppTheme.primaryGreen;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFDDE5E7), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: _buildReportImage(report.imageUrl),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        localizations.translate(report.title),
                        style: TextStyle(
                          color: baseTeal,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    _statusChip(report.status, localizations),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  '${localizations.translate('reported_by')}:  ${report.reportedBy}',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  localizations.translate('description'),
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  localizations.translate(report.description),
                  style: const TextStyle(
                    color: Color(0xFF334155),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  localizations.translate('location'),
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on, color: baseTeal, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        localizations.translate(report.location),
                        style: const TextStyle(
                          color: Color(0xFF334155),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            reportProvider.updateReportStatus(
                              report.id,
                              ReportStatus.rejected,
                            );
                            context.pop();
                          },
                          icon: const Icon(Icons.close, size: 18),
                          label: Text(localizations.translate('reject')),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            reportProvider.updateReportStatus(
                              report.id,
                              ReportStatus.accepted,
                            );
                            context.pop();
                          },
                          icon: const Icon(Icons.check, size: 18),
                          label: Text(localizations.translate('accept')),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: baseTeal,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (i) {
          if (i == 0) {
            context.pop();
          } else {
            context.go('/authority/dashboard');
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: baseTeal,
        unselectedItemColor: const Color(0xFF94A3B8),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.list_alt),
            label: localizations.translate('reports'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.chat_bubble_outline),
            label: localizations.translate('messages'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.description_outlined),
            label: localizations.translate('analytics'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            label: localizations.translate('settings'),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(ReportStatus status, AppLocalizations localizations) {
    if (status == ReportStatus.pending) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3CD),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFFDE68A), width: 1),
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
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
    }

    final text = switch (status) {
      ReportStatus.accepted => localizations.translate('accepted'),
      ReportStatus.rejected => localizations.translate('rejected'),
      ReportStatus.resolved => localizations.translate('resolved'),
      _ => localizations.translate('pending'),
    };
    final fg = switch (status) {
      ReportStatus.accepted => AppTheme.primaryGreen,
      ReportStatus.rejected => const Color(0xFFDC2626),
      ReportStatus.resolved => AppTheme.primaryGreen,
      _ => const Color(0xFFB45309),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: fg.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _buildReportImage(String imageUrl) {
    final isNetwork =
        imageUrl.startsWith('http://') || imageUrl.startsWith('https://');
    if (isNetwork) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: const Color(0xFFF1F5F9),
            child: const Center(
              child: Icon(Icons.image, size: 64, color: Color(0xFF94A3B8)),
            ),
          );
        },
      );
    }

    final file = File(imageUrl);
    if (file.existsSync()) {
      return Image.file(file, fit: BoxFit.cover);
    }

    return Container(
      color: const Color(0xFFF1F5F9),
      child: const Center(
        child: Icon(Icons.image, size: 64, color: Color(0xFF94A3B8)),
      ),
    );
  }
}
