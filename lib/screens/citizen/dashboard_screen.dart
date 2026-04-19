import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import 'home_tab.dart';
import 'track_tab.dart';
import 'rewards_tab.dart';
import 'account_tab.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';

class CitizenDashboardScreen extends StatefulWidget {
  const CitizenDashboardScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<CitizenDashboardScreen> createState() => _CitizenDashboardScreenState();
}

class _CitizenDashboardScreenState extends State<CitizenDashboardScreen> {
  late int _currentIndex;

  final List<Widget> _tabs = [
    const HomeTab(),
    const TrackTab(),
    const RewardsTab(),
    const AccountTab(),
  ];

  DateTime? _lastBackPressTime;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _tabs.length - 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.needsCitizenEmailVerification) {
        final u = FirebaseAuth.instance.currentUser;
        context.goNamed(
          'citizenVerifyEmail',
          extra: u?.email ?? '',
        );
      }
    });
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

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          final shouldPop = await _onWillPop();
          if (shouldPop && mounted) {
            // Exit the app
            // Note: This is platform-specific, for mobile you might want to use SystemNavigator.pop()
          }
        }
      },
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _tabs),
        floatingActionButton: Transform.translate(
          offset: const Offset(0, 30), // lower to match the mock
          child: FloatingActionButton(
            onPressed: () {
              context.push('/citizen/report-issue');
            },
            backgroundColor: AppTheme.primaryGreen,
            shape: const CircleBorder(),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: Container(
          color: Colors.white,
          child: BottomAppBar(
            color: Colors.white,
            shape: const CircularNotchedRectangle(),
            notchMargin: 8,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home, localizations.translate('home'), 0),
                _buildNavItem(
                  Icons.description,
                  localizations.translate('track'),
                  1,
                ),
                const SizedBox(width: 40), // Space for FAB
                _buildNavItem(
                  Icons.workspace_premium_outlined,
                  localizations.translate('rewards'),
                  2,
                ),
                _buildNavItem(
                  Icons.person,
                  localizations.translate('account'),
                  3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? AppTheme.primaryGreen : const Color(0xFF94A3B8);
    return InkWell(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
