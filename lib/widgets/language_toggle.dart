import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../utils/app_localizations.dart';
import '../utils/app_theme.dart';

class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          localizations.translate('language'),
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () {
            langProvider.toggleLanguage();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: langProvider.isArabic 
                  ? AppTheme.primaryGreen 
                  : Colors.grey[300],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              langProvider.isArabic ? 'AR' : 'EN',
              style: TextStyle(
                color: langProvider.isArabic ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        GestureDetector(
          onTap: () {
            langProvider.toggleLanguage();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: !langProvider.isArabic 
                  ? AppTheme.primaryGreen 
                  : Colors.grey[300],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              !langProvider.isArabic ? 'AR' : 'EN',
              style: TextStyle(
                color: !langProvider.isArabic ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
