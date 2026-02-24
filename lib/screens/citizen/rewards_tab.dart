import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../models/report.dart';
import '../../data/mock_data.dart';
import '../../models/reward.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';

class RewardsTab extends StatelessWidget {
  const RewardsTab({super.key});
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final reportProvider = Provider.of<ReportProvider>(context);
    final user = authProvider.currentUser;
    final currentPoints = user?.points ?? 0;
    final currentLevel = user?.level ?? 1;
    // Match mock better: level 1 -> 60 points threshold
    final pointsForNextLevel = (currentLevel * 60).clamp(60, 999999);
    final remaining = (pointsForNextLevel - currentPoints).clamp(0, 999999);
    final progress = pointsForNextLevel == 0
        ? 0.0
        : (currentPoints / pointsForNextLevel);

    final userReports = reportProvider.getUserReports(
      authProvider.currentUser?.fullName ?? '',
    );
    final totalReports = userReports.length;
    final acceptedCount = userReports
        .where((r) => r.status == ReportStatus.accepted)
        .length;
    final pendingCount = userReports
        .where((r) => r.status == ReportStatus.pending)
        .length;
    final resolvedCount = userReports
        .where((r) => r.status == ReportStatus.resolved)
        .length;

    final bottomPadding =
        MediaQuery.of(context).viewPadding.bottom +
        kBottomNavigationBarHeight +
        90 + // Space for FAB (centerDocked)
        24;

    final baseTeal = AppTheme.primaryGreen;
    const pageBg = Color(0xFFF4FBF9);

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: baseTeal,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 112,
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizations.translate('rewards_achievements'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                height: 1.05,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.workspace_premium_outlined, size: 18),
                const SizedBox(width: 8),
                Text(
                  localizations.translate('achievements'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE8FFFB),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Points summary card (teal) - matches latest mock
            // Points / Level Card (yellow border, matches screenshot)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBF1), // Light cream/yellow background
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFFDE68A), // Yellow border
                  width: 2,
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Directionality(
                // Keep this card visually identical in English + Arabic.
                textDirection: TextDirection.ltr,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Row: Your Points (left) + Your Level mini-card (right)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left: Your Points
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                localizations.translate('your_points'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFBBF24),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.emoji_events,
                                      color: Color(0xFF92400E),
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '$currentPoints',
                                    style: const TextStyle(
                                      color: Color(0xFF92400E), // Brown
                                      fontSize: 36,
                                      fontWeight: FontWeight.w800,
                                      height: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Right: Your Level mini-card
                        SizedBox(
                          width: 110,
                          height: 76,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  localizations.translate('your_level'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$currentLevel',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: baseTeal,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    height: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Next Level Row
                    Row(
                      children: [
                        Text(
                          localizations.translate('next_level'),
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '$remaining ${localizations.translate('points_to_next_level')}',
                            style: const TextStyle(
                              color: Color(0xFF334155),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Progress Bar (force LTR)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          minHeight: 10,
                          backgroundColor: const Color(0xFFE5E7EB),
                          valueColor: AlwaysStoppedAnimation<Color>(baseTeal),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Your Statistics Card
            Container(
              width: double.infinity,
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
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    // Force layout LTR so the icon sits on the physical right side
                    // even when the app is in Arabic (RTL).
                    textDirection: TextDirection.ltr,
                    children: [
                      Expanded(
                        child: Text(
                          localizations.translate('your_statistics'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: baseTeal,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..scale(-1.0, 1.0, 1.0),
                        child: Icon(
                          Icons.trending_up,
                          color: baseTeal,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _statTile(
                          value: '$totalReports',
                          label: localizations.translate('total_reports'),
                          bg: const Color(0xFFEFF6FF),
                          fg: const Color(0xFF2563EB),
                        ),
                      ),
                      const SizedBox(width: 12, height: 100),
                      Expanded(
                        child: _statTile(
                          value: '$acceptedCount',
                          label: localizations.translate('accepted'),
                          bg: const Color(0xFFEFFDF4),
                          fg: const Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _statTile(
                          value: '$pendingCount',
                          label: localizations.translate('pending'),
                          bg: const Color(0xFFFFFBEB),
                          fg: const Color(0xFFD97706),
                        ),
                      ),
                      const SizedBox(width: 8, height: 100),
                      Expanded(
                        child: _statTile(
                          value: '$resolvedCount',
                          label: localizations.translate('resolved'),
                          bg: const Color(0xFFF5F3FF),
                          fg: const Color(0xFF7C3AED),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Earned Badges Card
            Container(
              width: double.infinity,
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
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.workspace_premium_outlined,
                        color: baseTeal,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        localizations.translate('earned_badges'),
                        style: TextStyle(
                          color: baseTeal,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.80,
                        ),
                    itemCount: mockRewards.length,
                    itemBuilder: (context, index) {
                      final reward = mockRewards[index];
                      // Match screenshot: only show the first badge as "earned" (blue)
                      final isEarned = reward.isUnlocked && index == 0;
                      return _badgeTile(
                        reward,
                        isEarned,
                        baseTeal,
                        localizations,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statTile({
    required String value,
    required String label,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: fg,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  IconData _badgeIconFor(Reward reward) {
    switch (reward.icon) {
      case 'badge_first_report':
        return Icons.star_border_rounded;
      case 'badge_active_reporter':
        return Icons.my_location_outlined;
      case 'badge_dedicated_reporter':
        return Icons.trending_up;
      case 'badge_point_collector':
        return Icons.flash_on_outlined;
      case 'badge_point_master':
        return Icons.emoji_events_outlined;
      case 'badge_category_explorer':
        return Icons.workspace_premium_outlined;
      default:
        return Icons.verified_outlined;
    }
  }

  Widget _badgeTile(
    Reward reward,
    bool isEarned,
    Color baseTeal,
    AppLocalizations localizations,
  ) {
    final bg = isEarned ? const Color(0xFF2563EB) : const Color(0xFFF3F4F6);
    final fg = isEarned ? Colors.white : const Color(0xFF94A3B8);
    final subFg = isEarned ? const Color(0xFFDDEBFF) : const Color(0xFF94A3B8);
    final icon = _badgeIconFor(reward);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isEarned ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB),
          width: 1,
        ),
        boxShadow: isEarned
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.10),
                  blurRadius: 16,
                  offset: const Offset(0, 10),
                ),
              ]
            : [],
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Stack(
        children: [
          if (isEarned)
            const Positioned(
              top: 0,
              left: 0,
              child: Icon(Icons.star_rounded, size: 16, color: Colors.white),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: fg, size: 34),
              const SizedBox(height: 12),
              Text(
                localizations.translate(reward.title),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                localizations.translate(reward.description),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: subFg,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
