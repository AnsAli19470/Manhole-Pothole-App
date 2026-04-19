import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../utils/app_localizations.dart';
import '../utils/app_theme.dart';
import '../utils/national_id_utils.dart';

/// Resolves a label; if [AppLocalizations.translate] returns the raw key (lookup
/// failed), uses readable fallbacks so the UI never shows snake_case keys.
String _label(AppLocalizations loc, String key) {
  final translated = loc.translate(key);
  if (translated != key) return translated;

  const en = <String, String>{
    'forgot_password_title': 'Forgot your password?',
    'forgot_password_subtitle_citizen':
        'Enter your 10-digit National ID or Iqama. We will email you a secure link to set a new password for your account.',
    'forgot_password_subtitle_authority':
        'Enter the email address you use for your authority account. We will send you a link to choose a new password.',
    'send_reset_link': 'Send reset email',
    'reset_email_sent':
        'If we find an account, you will receive an email shortly. Open the link to set a new password, then sign in again.',
    'back_to_login': 'Back to sign in',
  };
  const ar = <String, String>{
    'forgot_password_title': 'هل نسيت كلمة المرور؟',
    'forgot_password_subtitle_citizen':
        'أدخل رقم الهوية أو الإقامة المكوّن من 10 أرقام. سنرسل إلى بريدك المسجّل رابطًا آمناً لتعيين كلمة مرور جديدة.',
    'forgot_password_subtitle_authority':
        'أدخل البريد الإلكتروني الذي تستخدمه لحساب الهيئة. سنرسل إليك رابطاً لاختيار كلمة مرور جديدة.',
    'send_reset_link': 'إرسال بريد إعادة التعيين',
    'reset_email_sent':
        'إن وُجد حساب مرتبط بهذا البريد، ستصلك رسالة قريباً. افتح الرابط لتعيين كلمة مرور جديدة ثم سجّل الدخول.',
    'back_to_login': 'العودة إلى تسجيل الدخول',
  };
  return loc.isRTL ? (ar[key] ?? en[key] ?? key) : (en[key] ?? key);
}

/// Citizen: reset via National ID → email lookup. Authority: reset via email.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, required this.isAuthority});

  final bool isAuthority;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nationalIdController = TextEditingController();
  final _emailController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _nationalIdController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final loc = AppLocalizations.of(context);
    setState(() => _busy = true);
    final String? err;
    if (widget.isAuthority) {
      err = await auth.sendAuthorityPasswordResetEmail(_emailController.text);
    } else {
      err = await auth.sendCitizenPasswordResetEmail(_nationalIdController.text);
    }
    if (!mounted) return;
    setState(() => _busy = false);

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: Colors.red),
      );
      return;
    }

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(_label(loc, 'forgot_password_title')),
        content: Text(_label(loc, 'reset_email_sent')),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // dialog
              if (context.mounted) {
                Navigator.of(context).pop(); // forgot-password screen → login
              }
            },
            child: Text(_label(loc, 'back_to_login')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(_label(loc, 'forgot_password_title')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.isAuthority
                          ? _label(loc, 'forgot_password_subtitle_authority')
                          : _label(loc, 'forgot_password_subtitle_citizen'),
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (widget.isAuthority) ...[
                      Text(
                        loc.translate('email'),
                        style: TextStyle(
                          color: AppTheme.primaryGreen,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                        ),
                        decoration: _fieldDecoration(context),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!v.trim().contains('@')) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                    ] else ...[
                      Text(
                        loc.translate('national_id'),
                        style: TextStyle(
                          color: AppTheme.primaryGreen,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nationalIdController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                        ),
                        decoration: _fieldDecoration(context),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your National ID/Iqama';
                          }
                          if (!NationalIdUtils.isValidTenDigits(value)) {
                            return loc.translate('national_id_ten_digits');
                          }
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 28),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _busy ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _busy
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _label(loc, 'send_reset_link'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () {
                              if (Navigator.of(context).canPop()) {
                                Navigator.of(context).pop();
                              } else {
                                context.go(
                                  widget.isAuthority
                                      ? '/authority/login'
                                      : '/citizen/login',
                                );
                              }
                            },
                      child: Text(
                        _label(loc, 'back_to_login'),
                        style: TextStyle(
                          color: AppTheme.primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(BuildContext context) {
    return InputDecoration(
      filled: true,
      fillColor: AppTheme.secondaryGreen,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 20,
      ),
    );
  }
}
