import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/app_localizations.dart';
import '../utils/app_theme.dart';
import '../widgets/language_toggle.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Language Toggle at top
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Align(
                alignment: Alignment.topRight,
                child: const LanguageToggle(),
              ),
            ),
            // Main Content
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),
                        // App Logo
                        ClipOval(
                          child: Image.asset(
                            'lib/assets/images/app_icon.png',
                            width: 180,
                            height: 180,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 32),
                        // App Name
                        Text(
                          localizations.translate('app_name'),
                          style: Theme.of(context).textTheme.displayLarge
                              ?.copyWith(
                                color: AppTheme.primaryGreen,
                                fontWeight: FontWeight.bold,
                                fontSize: 36,
                              ),
                        ),
                        const SizedBox(height: 12),
                        // Tagline
                        Text(
                          localizations.translate('tagline'),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: AppTheme.primaryGreen,
                                fontSize: 18,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        // AI-Powered description in gray
                        Text(
                          localizations.translate('ai_powered'),
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: Colors.grey[600], fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        // Vision 2030 Badge (light blue/teal)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0F2F1), // Light teal
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            textDirection: localizations.isRTL
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            children: localizations.isRTL
                                ? [
                                    Text(
                                      localizations.translate('vision_2030'),
                                      style: TextStyle(
                                        color: AppTheme.primaryGreen,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.verified,
                                      color: AppTheme.primaryGreen,
                                      size: 20,
                                    ),
                                  ]
                                : [
                                    Text(
                                      localizations.translate('vision_2030'),
                                      style: TextStyle(
                                        color: AppTheme.primaryGreen,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.verified,
                                      color: AppTheme.primaryGreen,
                                      size: 20,
                                    ),
                                  ],
                          ),
                        ),
                        const SizedBox(height: 48),
                        // Get Started Button with lightning icon
                        ElevatedButton(
                          onPressed: () {
                            context.go('/role-selection');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 48,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            textDirection: localizations.isRTL
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            children: localizations.isRTL
                                ? [
                                    Text(
                                      localizations.translate('get_started'),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.bolt, color: Colors.white),
                                  ]
                                : [
                                    Text(
                                      localizations.translate('get_started'),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.bolt, color: Colors.white),
                                  ],
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
