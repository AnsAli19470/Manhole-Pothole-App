import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/splash_screen.dart';
import '../screens/role_selection_screen.dart';
import '../screens/citizen/login_screen.dart';
import '../screens/citizen/signup_screen.dart';
import '../screens/citizen/verify_email_screen.dart';
import '../screens/citizen/dashboard_screen.dart';
import '../screens/citizen/report_issue_screen.dart';
import '../screens/authority/login_screen.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/authority/dashboard_screen.dart';
import '../screens/authority/report_detail_screen.dart';
import '../screens/authority/analytics_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

final GoRouter router = GoRouter(
  navigatorKey: navigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/role-selection',
      builder: (context, state) => const RoleSelectionScreen(),
    ),
    // Citizen Routes
    GoRoute(
      path: '/citizen/login',
      builder: (context, state) => const CitizenLoginScreen(),
    ),
    GoRoute(
      path: '/citizen/forgot-password',
      builder: (context, state) =>
          const ForgotPasswordScreen(isAuthority: false),
    ),
    GoRoute(
      path: '/citizen/signup',
      builder: (context, state) => const CitizenSignUpScreen(),
    ),
    GoRoute(
      name: 'citizenVerifyEmail',
      path: '/citizen/verify-email',
      builder: (context, state) {
        final extra = state.extra;
        final email = extra is String
            ? extra
            : (state.uri.queryParameters['email'] ?? '');
        return VerifyEmailScreen(contactEmail: email);
      },
    ),
    GoRoute(
      path: '/citizen/dashboard',
      builder: (context, state) {
        final tabParam = state.uri.queryParameters['tab'];
        final tabIndex = int.tryParse(tabParam ?? '') ?? 0;
        return CitizenDashboardScreen(initialIndex: tabIndex);
      },
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) {
        final tabParam = state.uri.queryParameters['tab'];
        final tabIndex = int.tryParse(tabParam ?? '') ?? 0;
        return CitizenDashboardScreen(initialIndex: tabIndex);
      },
    ),
    GoRoute(
      path: '/citizen/report-issue',
      builder: (context, state) => const ReportIssueScreen(),
    ),
    // Authority Routes
    GoRoute(
      path: '/authority/login',
      builder: (context, state) => const AuthorityLoginScreen(),
    ),
    GoRoute(
      path: '/authority/forgot-password',
      builder: (context, state) =>
          const ForgotPasswordScreen(isAuthority: true),
    ),
    GoRoute(
      path: '/authority/dashboard',
      builder: (context, state) {
        final tab = (state.uri.queryParameters['tab'] ?? '').toLowerCase();
        final idx = switch (tab) {
          'accepted' => 0,
          'pending' => 1,
          'rejected' => 2,
          _ => 1,
        };
        return AuthorityDashboardScreen(initialStatusTabIndex: idx);
      },
    ),
    GoRoute(
      path: '/authority/report-detail/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return ReportDetailScreen(reportId: id);
      },
    ),
    GoRoute(
      path: '/authority/analytics',
      builder: (context, state) => const AnalyticsScreen(),
    ),
  ],
);
