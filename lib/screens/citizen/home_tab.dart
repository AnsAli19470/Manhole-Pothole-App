import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../models/report.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final reportProvider = Provider.of<ReportProvider>(context);
    final baseTeal = AppTheme.primaryGreen;

    final uid = authProvider.currentUser?.id;
    final myReports = reportProvider.getUserReportsByUid(
      uid,
      authProvider.currentUser?.fullName,
    )
      ..sort((a, b) => b.date.compareTo(a.date));
    final totalReports = myReports.length;
    final pendingReports =
        myReports.where((r) => r.status == ReportStatus.pending).length;
    final resolvedReports =
        myReports.where((r) => r.status == ReportStatus.resolved).length;

    final mediaQuery = MediaQuery.of(context);
    // Calculate bottom padding more conservatively
    final bottomPadding =
        mediaQuery.viewPadding.bottom +
        kBottomNavigationBarHeight +
        120 + // Space for FAB (centerDocked) + extra margin
        50; // Extra padding for safety (increased to fix overflow)

    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false, // Let SingleChildScrollView handle bottom padding
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TEAL TOP SECTION (align header by locale direction)
                    Directionality(
                      textDirection: localizations.isRTL
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      child: Container(
                        width: double.infinity,
                        color: baseTeal,
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                        child: Column(
                          // In RTL Directionality, CrossAxisAlignment.start = right side.
                          // In LTR Directionality, CrossAxisAlignment.start = left side.
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Section — TextAlign.start respects Directionality
                            // (rtl → right, ltr → left) automatically.
                            Text(
                              localizations.translate('welcome_back'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                              ),
                              textAlign: TextAlign.start,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              authProvider.currentUser?.fullName ?? 'User',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                height: 1.1,
                              ),
                              textAlign: TextAlign.start,
                            ),
                            const SizedBox(height: 16),
                            // Stats Row
                            Row(
                              children: [
                                Expanded(
                                  child: _buildStatCard(
                                    context,
                                    localizations.translate('total_reports'),
                                    '$totalReports',
                                    Icons.trending_up,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildStatCard(
                                    context,
                                    localizations.translate('pending'),
                                    '$pendingReports',
                                    Icons.access_time,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildStatCard(
                                    context,
                                    localizations.translate('resolved'),
                                    '$resolvedReports',
                                    Icons.check_circle_outline,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Your Points Card
                            Container(
                              decoration: BoxDecoration(
                                color: Color.lerp(baseTeal, Colors.white, 0.12),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.18),
                                  width: 1,
                                ),
                              ),
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                14,
                                16,
                                14,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    localizations.translate('your_points'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: localizations.isRTL
                                        ? [
                                            // RTL: badge → points → button → spacer(left)
                                            Container(
                                              width: 48,
                                              height: 48,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFFC107),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: const Icon(
                                                Icons
                                                    .workspace_premium_outlined,
                                                color: Color(0xFF5D4A00),
                                                size: 26,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Text(
                                              '${authProvider.currentUser?.points ?? 0}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 32,
                                                fontWeight: FontWeight.w700,
                                                height: 1.0,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            ElevatedButton(
                                              onPressed: () {
                                                context.go(
                                                  '/citizen/dashboard?tab=2',
                                                );
                                              },
                                              style: ElevatedButton.styleFrom(
                                                elevation: 0,
                                                backgroundColor: Colors.white,
                                                foregroundColor: baseTeal,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 18,
                                                      vertical: 10,
                                                    ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                              child: Text(
                                                localizations.translate(
                                                  'view_rewards',
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            const Spacer(),
                                          ]
                                        : [
                                            // LTR: icon + points left, button on right
                                            Container(
                                              width: 48,
                                              height: 48,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFFC107),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: const Icon(
                                                Icons
                                                    .workspace_premium_outlined,
                                                color: Color(0xFF5D4A00),
                                                size: 26,
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Text(
                                              '${authProvider.currentUser?.points ?? 0}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 32,
                                                fontWeight: FontWeight.w700,
                                                height: 1.0,
                                              ),
                                            ),
                                            const Spacer(),
                                            ElevatedButton(
                                              onPressed: () {
                                                context.go(
                                                  '/citizen/dashboard?tab=2',
                                                );
                                              },
                                              style: ElevatedButton.styleFrom(
                                                elevation: 0,
                                                backgroundColor: Colors.white,
                                                foregroundColor: baseTeal,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 18,
                                                      vertical: 10,
                                                    ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                              child: Text(
                                                localizations.translate(
                                                  'view_rewards',
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 60),
                          ],
                        ),
                      ),
                    ),

                    // Report Issue Card (overlaps teal and white sections)
                    Transform.translate(
                      offset: const Offset(0, -50),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Color.lerp(baseTeal, Colors.black, 0.15),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: InkWell(
                              onTap: () {
                                context.push('/citizen/report-issue');
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 36,
                                ),
                                child: Row(
                                  textDirection: localizations.isRTL
                                      ? TextDirection.rtl
                                      : TextDirection.ltr,
                                  children: [
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        color: Color.lerp(
                                          baseTeal,
                                          Colors.white,
                                          0.15,
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt_outlined,
                                        color: Colors.white,
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: localizations.isRTL
                                            ? CrossAxisAlignment.end
                                            : CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            localizations.translate(
                                              'report_issue',
                                            ),
                                            textAlign: localizations.isRTL
                                                ? TextAlign.right
                                                : TextAlign.left,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 17,
                                              fontWeight: FontWeight.w700,
                                              height: 1.2,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            localizations.translate(
                                              'report_issue_subtitle',
                                            ),
                                            textAlign: localizations.isRTL
                                                ? TextAlign.right
                                                : TextAlign.left,
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(
                                                0.85,
                                              ),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w400,
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // WHITE BOTTOM SECTION (matches screenshot)
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(22),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            localizations.translate('your_reports'),
                            style: const TextStyle(
                              color: Color(0xFF2D3748),
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (myReports.isEmpty)
                            Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFFE3E7EA),
                                  width: 1,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 26,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFCBD5DB),
                                        width: 3,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.priority_high,
                                      color: Color(0xFFCBD5DB),
                                      size: 36,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Text(
                                    localizations.translate('no_reports_yet'),
                                    style: const TextStyle(
                                      color: Color(0xFF2D3748),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    localizations.translate(
                                      'start_reporting_city_issues',
                                    ),
                                    style: const TextStyle(
                                      color: Color(0xFF94A3B8),
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          else
                            ...myReports.map(
                              (r) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _HomeReportSummaryCard(
                                  report: r,
                                  localizations: localizations,
                                  baseTeal: baseTeal,
                                ),
                              ),
                            ),
                          SizedBox(height: bottomPadding),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final baseTeal = AppTheme.primaryGreen;

    return SizedBox(
      height: 200,
      child: Container(
        decoration: BoxDecoration(
          color: Color.lerp(baseTeal, Colors.white, 0.10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.20), width: 1),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon circle
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.18),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 30),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 30),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.92),
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeReportSummaryCard extends StatelessWidget {
  const _HomeReportSummaryCard({
    required this.report,
    required this.localizations,
    required this.baseTeal,
  });

  final Report report;
  final AppLocalizations localizations;
  final Color baseTeal;

  @override
  Widget build(BuildContext context) {
    final shortId = report.id.length > 8
        ? report.id.substring(report.id.length - 8)
        : report.id;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.go('/home?tab=1'),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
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
            textDirection: TextDirection.ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _reportThumb(report.imageUrl),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${localizations.translate('Report')} #$shortId',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        localizations.translate(report.location),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: baseTeal,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _statusChip(report.status),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusChip(ReportStatus status) {
    switch (status) {
      case ReportStatus.pending:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      case ReportStatus.accepted:
        return _pill(localizations.translate('accepted'), baseTeal);
      case ReportStatus.resolved:
        return _pill(localizations.translate('resolved'), baseTeal);
      case ReportStatus.rejected:
        return _pill(localizations.translate('rejected'), Colors.red);
    }
  }

  Widget _pill(String text, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: fg.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _reportThumb(String imageUrl) {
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
}
