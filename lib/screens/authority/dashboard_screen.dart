import 'package:flutter/material.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/report_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/report.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';

class AuthorityDashboardScreen extends StatefulWidget {
  const AuthorityDashboardScreen({super.key});

  @override
  State<AuthorityDashboardScreen> createState() =>
      _AuthorityDashboardScreenState();
}

class _AuthorityDashboardScreenState extends State<AuthorityDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _statusTabController;
  DateTime? _lastBackPressTime;
  int _bottomIndex = 0;

  @override
  void initState() {
    super.initState();
    // Initialize with 3 tabs: Accepted, Pending, Rejected
    _statusTabController = TabController(length: 3, vsync: this);
    _statusTabController.index = 1; // Start with Pending tab
  }

  @override
  void dispose() {
    _statusTabController.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    final now = DateTime.now();
    if (_lastBackPressTime == null ||
        now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
      _lastBackPressTime = now;
      final localizations = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.translate('exit_app_message')),
          duration: const Duration(seconds: 2),
        ),
      );
      return false;
    }
    return true;
  }

  void _handleLogout() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.logout();
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final reportProvider = Provider.of<ReportProvider>(context);
    final baseTeal = AppTheme.primaryGreen;
    const pageBg = Color(0xFFF4FBF9);

    final acceptedCount = reportProvider.acceptedReports.length;
    final pendingCount = reportProvider.pendingReports.length;
    final rejectedCount = reportProvider.rejectedReports.length;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          final shouldPop = await _onWillPop();
          if (shouldPop && mounted) {
            // Exit the app
          }
        }
      },
      child: Scaffold(
        backgroundColor: pageBg,
        appBar: AppBar(
          backgroundColor: baseTeal,
          foregroundColor: Colors.white,
          elevation: 0,
          toolbarHeight: _bottomIndex == 2 ? 96 : kToolbarHeight,
          leading: _bottomIndex == 0
              ? IconButton(icon: const Icon(Icons.menu), onPressed: () {})
              : null,
          title: _bottomIndex == 2
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations.translate('generate_documents'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      localizations.translate('generate_documents_subtitle'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFE8FFFB),
                        height: 1.15,
                      ),
                    ),
                  ],
                )
              : Text(
                  _bottomIndex == 0
                      ? localizations.translate('reports')
                      : _bottomIndex == 1
                      ? localizations.translate('messages')
                      : _bottomIndex == 3
                      ? localizations.translate('settings')
                      : localizations.translate('analytics'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
          actions: _bottomIndex == 0
              ? [
                  IconButton(
                    icon: const Icon(Icons.notifications_none),
                    onPressed: () {},
                  ),
                  IconButton(icon: const Icon(Icons.search), onPressed: () {}),
                ]
              : const [],
          bottom: _bottomIndex == 0
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(62),
                  child: Container(
                    color: baseTeal,
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A6E67),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TabBar(
                        controller: _statusTabController,
                        indicator: BoxDecoration(
                          color: const Color(0xFF138C84),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        labelColor: Colors.white,
                        unselectedLabelColor: const Color(0xFFE8FFFB),
                        labelPadding: EdgeInsets.zero,
                        tabs: [
                          _StatusTab(
                            label: localizations.translate('accepted'),
                            count: acceptedCount,
                          ),
                          _StatusTab(
                            label: localizations.translate('pending'),
                            count: pendingCount,
                          ),
                          _StatusTab(
                            label: localizations.translate('rejected'),
                            count: rejectedCount,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : null,
        ),
        body: _buildBody(reportProvider, localizations, baseTeal),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _bottomIndex,
          onTap: (i) => setState(() => _bottomIndex = i),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: baseTeal,
          unselectedItemColor: const Color(0xFF94A3B8),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.list_alt),
              // Bottom nav should use the short tab label (Issues), not the screen title (All Issues)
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
      ),
    );
  }

  Widget _buildBody(
    ReportProvider reportProvider,
    AppLocalizations localizations,
    Color baseTeal,
  ) {
    if (_bottomIndex == 0) {
      return TabBarView(
        controller: _statusTabController,
        children: [
          _buildReportsList(
            reportProvider.acceptedReports,
            localizations,
            baseTeal,
          ),
          _buildReportsList(
            reportProvider.pendingReports,
            localizations,
            baseTeal,
          ),
          _buildReportsList(
            reportProvider.rejectedReports,
            localizations,
            baseTeal,
          ),
        ],
      );
    }

    if (_bottomIndex == 2) {
      return _AuthorityAnalyticsTab(baseTeal: baseTeal);
    }

    if (_bottomIndex == 3) {
      return _AuthoritySettingsTab(onLogout: _handleLogout);
    }

    return Center(
      child: Text(
        localizations.translate('messages'),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildReportsList(
    List<Report> reports,
    AppLocalizations localizations,
    Color baseTeal,
  ) {
    if (reports.isEmpty) {
      return Center(
        child: Text(
          localizations.translate('no_reports_yet'),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: reports.length,
      itemBuilder: (context, index) {
        final report = reports[index];
        final shortId = report.id.length > 8
            ? report.id.substring(report.id.length - 8)
            : report.id;

        return InkWell(
          onTap: () => context.push('/authority/report-detail/${report.id}'),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDDE5E7), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 14,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.all(12),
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: baseTeal,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 14, color: baseTeal),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              localizations.translate(report.location),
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
                      Text(
                        '${localizations.translate('Report')} #$shortId',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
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
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 16,
                            color: baseTeal,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '0',
                            style: TextStyle(
                              color: baseTeal,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildStatusChip(report.status, localizations),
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
    if (status == ReportStatus.pending) {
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
      ReportStatus.rejected => Colors.red,
      ReportStatus.resolved => AppTheme.primaryGreen,
      _ => const Color(0xFFB45309),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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

class _StatusTab extends StatelessWidget {
  const _StatusTab({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthoritySettingsTab extends StatelessWidget {
  const _AuthoritySettingsTab({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text(localizations.translate('logout')),
            onTap: onLogout,
          ),
        ],
      ),
    );
  }
}

class _AuthorityAnalyticsTab extends StatefulWidget {
  const _AuthorityAnalyticsTab({required this.baseTeal});

  final Color baseTeal;

  @override
  State<_AuthorityAnalyticsTab> createState() => _AuthorityAnalyticsTabState();
}

class _AuthorityAnalyticsTabState extends State<_AuthorityAnalyticsTab> {
  String _selectedRangeKey = 'this_month';
  String _selectedStatusKey = 'all';

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final reportProvider = Provider.of<ReportProvider>(context);
    final baseTeal = widget.baseTeal;

    final total = reportProvider.reports.length;
    final pendingCount = reportProvider.pendingReports.length;
    final acceptedCount = reportProvider.acceptedReports.length;
    final rejectedCount = reportProvider.rejectedReports.length;
    final resolvedCount = reportProvider.resolvedReports.length;

    final topIssueTypes = reportProvider.getIssueTypeStats().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        children: [
          _dateRangeCard(localizations, baseTeal),
          const SizedBox(height: 14),
          _filterByStatusCard(localizations, baseTeal),
          const SizedBox(height: 14),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations.translate('status'),
                  style: TextStyle(
                    color: baseTeal,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                _statusRowPill(
                  label: localizations.translate('pending'),
                  pillBg: const Color(0xFFFFF3CD),
                  pillFg: const Color(0xFFB45309),
                  dot: const Color(0xFFFBBF24),
                  value: pendingCount,
                  max: total == 0 ? 1 : total,
                ),
                const SizedBox(height: 10),
                _statusRowPill(
                  label: localizations.translate('accepted'),
                  pillBg: const Color(0xFFEFFDF4),
                  pillFg: const Color(0xFF16A34A),
                  dot: const Color(0xFF16A34A),
                  value: acceptedCount,
                  max: total == 0 ? 1 : total,
                ),
                const SizedBox(height: 10),
                _statusRowPill(
                  label: localizations.translate('resolved'),
                  pillBg: const Color(0xFFEFFDF4),
                  pillFg: const Color(0xFF16A34A),
                  dot: const Color(0xFF16A34A),
                  value: resolvedCount,
                  max: total == 0 ? 1 : total,
                  leadingIcon: Icons.check_box,
                ),
                const SizedBox(height: 10),
                _statusRowPill(
                  label: localizations.translate('rejected'),
                  pillBg: const Color(0xFFFEE2E2),
                  pillFg: const Color(0xFFDC2626),
                  dot: const Color(0xFFDC2626),
                  value: rejectedCount,
                  max: total == 0 ? 1 : total,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations.translate('top_issue_types'),
                  style: TextStyle(
                    color: baseTeal,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                if (topIssueTypes.isNotEmpty)
                  _topIssueRow(
                    baseTeal: baseTeal,
                    index: 1,
                    label: localizations.translate(topIssueTypes.first.key),
                    count: topIssueTypes.first.value,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 48,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: const Color(0xFF1F5E56),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(localizations.translate('generate_pdf_document')),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(localizations.translate('visualize_reports')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateRangeCard(AppLocalizations localizations, Color baseTeal) {
    final rangeKeys = const [
      'this_week',
      'this_month',
      'this_year',
      'all_time',
    ];
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 18, color: baseTeal),
              const SizedBox(width: 10),
              Text(
                localizations.translate('date_range'),
                style: TextStyle(color: baseTeal, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 12.0;
              final itemWidth = (constraints.maxWidth - spacing) / 2;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final key in rangeKeys)
                    SizedBox(
                      width: itemWidth,
                      child: _rangeOption(
                        label: localizations.translate(key),
                        selected: _selectedRangeKey == key,
                        onTap: () => setState(() => _selectedRangeKey = key),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _rangeOption({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF1F5E56) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF334155),
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterByStatusCard(AppLocalizations localizations, Color baseTeal) {
    final items = <_StatusFilterItem>[
      _StatusFilterItem(keyName: 'all', label: localizations.translate('all')),
      _StatusFilterItem(
        keyName: 'pending',
        label: localizations.translate('pending'),
        dot: const Color(0xFFFBBF24),
      ),
      _StatusFilterItem(
        keyName: 'accepted',
        label: localizations.translate('accepted'),
        dot: const Color(0xFF16A34A),
      ),
      _StatusFilterItem(
        keyName: 'resolved',
        label: localizations.translate('resolved'),
        leadingIcon: Icons.check_box,
        dot: const Color(0xFF16A34A),
      ),
      _StatusFilterItem(
        keyName: 'rejected',
        label: localizations.translate('rejected'),
        dot: const Color(0xFFDC2626),
      ),
    ];

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.filter_alt_outlined, size: 18, color: baseTeal),
              const SizedBox(width: 10),
              Text(
                localizations.translate('filter_by_status'),
                style: TextStyle(color: baseTeal, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final item in items)
                _statusFilterChip(
                  baseTeal: baseTeal,
                  item: item,
                  selected: _selectedStatusKey == item.keyName,
                  onTap: () =>
                      setState(() => _selectedStatusKey = item.keyName),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusFilterChip({
    required Color baseTeal,
    required _StatusFilterItem item,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final bg = selected ? baseTeal : const Color(0xFFF8FAFC);
    final fg = selected ? Colors.white : const Color(0xFF334155);

    Widget? leading;
    if (item.leadingIcon != null) {
      leading = Icon(
        item.leadingIcon,
        size: 16,
        color: selected ? fg : item.dot,
      );
    } else if (item.dot != null) {
      leading = Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: selected ? Colors.white : item.dot,
          shape: BoxShape.circle,
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? baseTeal : const Color(0xFFE2E8F0),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[leading, const SizedBox(width: 8)],
              Text(
                item.label,
                style: TextStyle(
                  color: fg,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE5E7), width: 1),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: child,
    );
  }

  Widget _topIssueRow({
    required Color baseTeal,
    required int index,
    required String label,
    required int count,
  }) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: baseTeal.withOpacity(0.85),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            '$index',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF334155),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: baseTeal.withOpacity(0.85),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  Widget _statusRowPill({
    required String label,
    required Color pillBg,
    required Color pillFg,
    required Color dot,
    required int value,
    required int max,
    IconData? leadingIcon,
  }) {
    final pct = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: pillBg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: dot.withOpacity(0.35), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 16, color: pillFg),
                const SizedBox(width: 6),
              ] else ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: pillFg,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 8,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFCBD5E1),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 14,
          child: Text(
            '$value',
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Color(0xFF334155),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusFilterItem {
  const _StatusFilterItem({
    required this.keyName,
    required this.label,
    this.dot,
    this.leadingIcon,
  });

  final String keyName;
  final String label;
  final Color? dot;
  final IconData? leadingIcon;
}
