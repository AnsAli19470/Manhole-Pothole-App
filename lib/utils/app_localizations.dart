import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // Splash & Onboarding
      'app_name': 'Amaar',
      'tagline': 'Building Better Cities Together',
      'ai_powered': 'AI-Powered Smart City Reporting',
      'vision_2030': 'Aligned with Saudi Vision 2030',
      'get_started': 'Get Started',
      'who_are_you': 'Who are you?',
      'citizen': 'Citizen/Resident',
      'authority': 'Authority',

      // Language
      'language': 'Language',
      'english': 'English',
      'arabic': 'Arabic',

      // Authentication
      'login': 'Log In',
      'signup': 'Sign Up',
      'national_id': 'National ID/Iqama',
      'password': 'Password',
      'forgot_password': 'Forgot password?',
      'forgot_password_title': 'Forgot your password?',
      'forgot_password_subtitle_citizen':
          'Enter your 10-digit National ID or Iqama. We will email you a secure link to set a new password for your account.',
      'forgot_password_subtitle_authority':
          'Enter the email address you use for your authority account. We will send you a link to choose a new password.',
      'send_reset_link': 'Send reset email',
      'reset_email_sent':
          'If we find an account, you will receive an email shortly. Open the link to set a new password, then sign in again.',
      'back_to_login': 'Back to sign in',
      'dont_have_account': "Don't have an account?",
      'create_account': 'Create a new account',
      'full_name': 'Full Name',
      'phone': 'Phone',
      'email': 'Email',
      'confirm_password': 'Confirm Password',
      'already_have_account': 'Already have an account?',

      // Email verification (Firebase sends a link, not a numeric code)
      'verify_email_title': 'Verify your email',
      'verify_email_body':
          'We sent a message to your inbox. Open the email and tap the verification link, then return here and tap Continue.',
      'verify_email_continue': 'Continue',
      'verify_email_resend': 'Resend email',
      'verify_email_resent': 'Verification email sent',
      'verify_email_resend_failed': 'Could not resend. Try again later.',
      'verify_email_not_verified_yet':
          'Not verified yet. Open the link in your email first.',
      'verify_email_check_failed': 'Could not verify. Check your connection.',

      // Dashboard
      'home': 'Home',
      'welcome_back': 'Welcome back,',
      'total_reports': 'Total Reports',
      'pending': 'Pending',
      'resolved': 'Resolved',
      'current_points': 'Points',
      'your_points': 'Your Points',
      'total_points': 'Total Points',
      'view_rewards': 'View Rewards',
      'report_issue': 'Report Issue',
      'report_issue_subtitle': 'Take a photo and AI will classify it',
      'no_reports_yet': 'No reports yet',
      'your_reports': 'Your Reports',
      'start_reporting_city_issues': 'Start reporting\ncity issues',

      // Track
      'track': 'Track',
      'track_issues': 'Track Issues',
      'all_reports': 'All Reports',
      'active_only': 'Active Only',
      'no_active_reports':
          'No active reports right now (pending or accepted). Try All reports.',

      // Rewards
      'rewards': 'Rewards',
      'rewards_achievements': 'Rewards & Achievements',
      'achievements': 'Achievements',
      'earned_badges': 'Earned Badges',
      'your_level': 'Your Level',
      'next_level': 'Next Level',
      'points_to_next_level': 'points to next level',
      'your_statistics': 'Your Statistics',
      'level': 'Level',
      'points': 'Points',

      // Account
      'account': 'Account',
      'manage_account': 'Manage Account',
      'name': 'Name',
      'phone_number': 'Phone Number',
      'account_type': 'Account Type',
      'national_id_ten_digits':
          'National ID / Iqama must be exactly 10 digits',
      'phone_ten_digits': 'Phone number must be exactly 10 digits',
      'residency_saudi_citizen': 'Saudi citizen',
      'residency_resident': 'Resident',
      'registering_as': 'Registering as',
      'member_since': 'Member Since',
      // Aliases (some screens pass title-cased strings as keys)
      'Manage Account': 'Manage Account',
      'Full Name': 'Full Name',
      'National ID': 'National ID/Iqama',
      'National ID/Iqama': 'National ID/Iqama',
      'Phone Number': 'Phone Number',
      'Email': 'Email',
      'Account Type': 'Account Type',
      'Member Since': 'Member Since',
      'Cancel': 'Cancel',
      'save': 'Save',
      'cancel': 'Cancel',
      'logout': 'Logout',
      'exit_app': 'Exit App',
      'exit_app_message': 'Do you want to exit the app?',
      'yes': 'Yes',
      'no': 'No',
      'all': 'All',

      // Report Issue
      'description': 'Description',
      'description_hint': 'A dangerous pothole...',
      'location': 'Location',
      'take_photo': 'Take Photo',
      'ai_powered_analysis': 'AI-Powered Analysis',
      'click_to_upload_or_drag_drop': 'Click to upload or drag and\ndrop',
      'take_picture': 'Take Picture',
      'upload_image': 'Upload Image',
      'ai_analyzing': 'AI Analyzing...',
      'detected_issue': 'Detected Issue',
      'confidence': 'Confidence',
      'submit': 'Submit',
      'next': 'Next',
      'use_my_location': 'Use My Location',
      'locating': 'Locating…',
      'search_location': 'Search for a location…',
      'road_maintenance': 'Road Maintenance',
      'you_can_edit_description': 'You can edit the description if needed',
      'submit_issue': 'Submit Issue',
      // Aliases (in case some screens pass literal keys)
      'you can edit the description if needed':
          'You can edit the description if needed',
      'submit issue': 'Submit Issue',

      // Authority
      'authority_login': 'Authority Login',
      'username': 'Username',
      'all_issues': 'All Issues',
      'issues': 'Issues',
      'reports': 'Reports',
      'messages': 'Messages',
      'settings': 'Settings',
      'generate_documents': 'Generate Documents',
      'generate_documents_subtitle':
          'Create comprehensive documents\nand visualize reports',
      'date_range': 'Date Range',
      'date_range_all_time_caption': 'All recorded dates (no date filter)',
      'analytics_period_covered': 'Active period (your device time):',
      'this_week': 'This Week',
      'this_month': 'This Month',
      'this_year': 'This Year',
      'all_time': 'All Time',
      'filter_by_status': 'Filter by Status',
      'in_progress': 'In Progress',
      'status': 'Status',
      'generate_pdf_document': 'Generate PDF Document',
      'pdf_report_title': 'Amaar — Authority report',
      'pdf_generated': 'Generated:',
      'pdf_total_reports': 'Total reports in scope',
      'pdf_status_breakdown': 'Status breakdown',
      'pdf_no_issue_types': 'No issue types for this selection.',
      'pdf_export_failed': 'Could not create PDF. Try again.',
      'visualize_reports': 'Visualize Reports',
      'analytics_chart_caption':
          'One chart: status counts and top issue types for your current filters.',
      'chart_close': 'Close',
      'accepted': 'Accepted',
      'rejected': 'Rejected',
      'reject': 'Reject',
      'accept': 'Accept',
      'reported_by': 'Reported by',
      'analytics': 'Analytics',
      'top_issue_types': 'Top Issue Types',
      'internal_notes': 'Internal Notes',
      'chat_with_citizen': 'Chat with Citizen',
      'pothole': 'Pothole',
      'Pothole': 'Pothole',
      'Pothole on Road': 'Pothole on Road',
    },
    'ar': {
      // Splash & Onboarding
      'app_name': 'عَمَار',
      'tagline': 'بناء مدن أفضل معًا',
      'ai_powered': 'الإبلاغ الذكي عن المدينة بالذكاء الاصطناعي',
      'vision_2030': 'متوافق مع رؤية السعودية ٢٠٣٠',
      'get_started': 'ابدأ',
      'who_are_you': 'من أنت؟',
      'citizen': 'مواطن/مقيم',
      'authority': 'جهة مختصة',

      // Language
      'language': 'اللغة',
      'english': 'الإنجليزية',
      'arabic': 'العربية',

      // Authentication
      'login': 'تسجيل الدخول',
      'signup': 'إنشاء حساب',
      'national_id': 'رقم الهوية/الإقامة',
      'password': 'كلمة المرور',
      'forgot_password': 'نسيت كلمة المرور؟',
      'forgot_password_title': 'هل نسيت كلمة المرور؟',
      'forgot_password_subtitle_citizen':
          'أدخل رقم الهوية أو الإقامة المكوّن من 10 أرقام. سنرسل إلى بريدك المسجّل رابطًا آمناً لتعيين كلمة مرور جديدة.',
      'forgot_password_subtitle_authority':
          'أدخل البريد الإلكتروني الذي تستخدمه لحساب الهيئة. سنرسل إليك رابطاً لاختيار كلمة مرور جديدة.',
      'send_reset_link': 'إرسال بريد إعادة التعيين',
      'reset_email_sent':
          'إن وُجد حساب مرتبط بهذا البريد، ستصلك رسالة قريباً. افتح الرابط لتعيين كلمة مرور جديدة ثم سجّل الدخول.',
      'back_to_login': 'العودة إلى تسجيل الدخول',
      'dont_have_account': 'ليس لديك حساب مسجل ؟',
      'create_account': 'إنشاء حساب جديد',
      'full_name': 'الاسم',
      // Keep both keys for backward compatibility (some screens use 'phone')
      'phone': 'رقم الهاتف',
      'phone number': 'رقم الهاتف',
      'email': 'البريد الإلكتروني',
      'confirm_password': 'تأكيد كلمة المرور',
      'already_have_account': 'لديك حساب بالفعل؟',

      // Email verification
      'verify_email_title': 'تحقَّق من بريدك الإلكتروني',
      'verify_email_body':
          'أرسلنا رسالة إلى بريدك. افتح البريد واضغط رابط التحقق، ثم عد هنا واضغط «متابعة».',
      'verify_email_continue': 'اكمل',
      'verify_email_resend': 'إعادة إرسال البريد',
      'verify_email_resent': 'تم إرسال بريد التحقق',
      'verify_email_resend_failed': 'تعذّر الإرسال. حاول لاحقًا.',
      'verify_email_not_verified_yet':
          'لم يتم التحقق بعد. افتح الرابط في بريدك أولًا.',
      'verify_email_check_failed': 'تعذّر التحقق. تحقق من الاتصال.',

      // Dashboard
      'home': 'الرئيسية',
      'welcome_back': 'مرحباً بعودتك',
      'total_reports': 'إجمالي البلاغات',
      'pending': 'قيد الانتظار',
      'resolved': 'تم الحل',
      'current_points': 'النقاط',
      'your_points': 'نقاطك',
      'total_points': 'إجمالي النقاط',
      'view_rewards': 'عرض المكافآت',
      'report_issue': 'الإبلاغ عن مشكلة',
      'report_issue_subtitle': 'التقط صورة وسيقوم الذكاء الاصطناعي بتصنيفها',
      'no_reports_yet': 'لا توجد بلاغات بعد',
      'your_reports': 'بلاغاتك',
      'start_reporting_city_issues': 'ابدأ الإبلاغ عن\nمشاكل المدينة',

      // Track
      'track': 'متابعة',
      'track_issues': 'متابعة البلاغات',
      'all_reports': 'جميع البلاغات',
      'active_only': 'النشطة فقط',
      'no_active_reports':
          'لا توجد بلاغات نشطة الآن (قيد الانتظار أو مقبولة). جرّب «جميع البلاغات».',

      // Rewards
      'rewards': 'المكافآت',
      'rewards_achievements': 'المكافآت والإنجازات',
      'achievements': 'الإنجازات',
      'earned_badges': '   الأوسمةالمكتسبة',
      'your_level': 'مستواك',
      'next_level': 'المستوى التالي',
      'points_to_next_level': 'نقطة للمستوى التالي',
      'your_statistics': 'إحصائياتك',
      'level': 'المستوى',
      'points': 'النقاط',

      // Account
      'account': 'الحساب',
      'manage_account': 'إدارة الحساب',
      'name': 'الاسم',
      'phone_number': 'رقم الهاتف',
      'account_type': 'نوع الحساب',
      'national_id_ten_digits':
          'يجب أن يتكون رقم الهوية/الإقامة من 10 أرقام',
      'phone_ten_digits': 'يجب أن يتكون رقم الجوال من 10 أرقام',
      'residency_saudi_citizen': 'مواطن سعودي',
      'residency_resident': 'مقيم',
      'registering_as': 'التسجيل كـ',
      'member_since': 'عضو منذ',
      // Aliases (some screens pass title-cased strings as keys)
      'Manage Account': 'إدارة الحساب',
      'Full Name': 'الاسم ',
      'National ID': 'رقم الهوية/الإقامة',
      'National ID/Iqama': 'رقم الهوية/الإقامة',
      'Phone Number': 'رقم الهاتف',
      'Email': 'البريد الإلكتروني',
      'Account Type': 'نوع الحساب',
      'Member Since': 'عضو منذ',
      'Cancel': 'إلغاء',
      'save': 'حفظ',
      'cancel': 'إلغاء',
      'logout': 'تسجيل الخروج',
      'exit_app': 'خروج من التطبيق',
      'exit_app_message': 'هل تريد الخروج من التطبيق؟',
      'yes': 'نعم',
      'no': 'لا',
      'all': 'الكل',

      // Report Issue
      'description': 'الوصف',
      'description_hint': 'حفرة خطيرة...',
      'location': 'الموقع',
      'take_photo': 'التقط صورة',
      'ai_powered_analysis': 'تحليل مدعوم بالذكاء الاصطناعي',
      'click_to_upload_or_drag_drop': 'التقط أو ارفع صورة لمشكلتك',
      'take_picture': 'التقاط صورة',
      'upload_image': 'رفع صورة',
      'ai_analyzing': 'جاري التحليل بالذكاء الاصطناعي...',
      'detected_issue': 'المشكلة المكتشفة',
      'confidence': 'الثقة',
      'submit': 'إرسال',
      'next': 'التالي',
      'use_my_location': 'استخدام موقعي',
      'locating': 'جارٍ تحديد الموقع…',
      'search_location': 'ابحث عن موقع…',
      'road_maintenance': 'صيانة الطرق',
      'you_can_edit_description': 'يمكنك تعديل الوصف إذا لزم الأمر',
      'submit_issue': 'إرسال البلاغ',
      // Aliases (in case some screens pass literal keys)
      'you can edit the description if needed':
          'يمكنك تعديل الوصف إذا لزم الأمر',
      'submit issue': 'إرسال البلاغ',

      // Authority
      'authority_login': 'تسجيل دخول السلطة',
      'username': 'اسم المستخدم',
      'all_issues': 'جميع المشكلات',
      'issues': 'البلاغات',
      'reports': 'البلاغات',
      'messages': 'الرسائل',
      'settings': 'الإعدادات',
      'generate_documents': 'إنشاء المستندات',
      'generate_documents_subtitle': 'إنشاء مستندات شاملة\nوعرض التقارير بصريا',
      'date_range': 'نطاق التاريخ',
      'date_range_all_time_caption': 'جميع التواريخ المسجّلة (بدون تصفية بالتاريخ)',
      'analytics_period_covered': 'الفترة المعتمدة (توقيت جهازك):',
      'this_week': 'هذا الأسبوع',
      'this_month': 'هذا الشهر',
      'this_year': 'هذا العام',
      'all_time': 'كل الوقت',
      'filter_by_status': 'تصفية حسب الحالة',
      'in_progress': 'قيد المعالجة',
      'status': 'الحالة',
      'generate_pdf_document': 'إنشاء مستند PDF',
      'pdf_report_title': 'عمّار — تقرير الهيئة',
      'pdf_generated': 'تاريخ الإنشاء:',
      'pdf_total_reports': 'إجمالي البلاغات ضمن المعايير',
      'pdf_status_breakdown': 'توزيع الحالات',
      'pdf_no_issue_types': 'لا توجد أنواع مشاكل لهذا التصفية.',
      'pdf_export_failed': 'تعذّر إنشاء ملف PDF. حاول مجددًا.',
      'visualize_reports': 'عرض التقارير',
      'analytics_chart_caption':
          'رسم واحد: عدد الحالات وأهم أنواع المشاكل حسب التصفية الحالية.',
      'chart_close': 'إغلاق',
      'accepted': 'مقبول',
      'rejected': 'مرفوض',
      'reject': 'رفض',
      'accept': 'قبول',
      'reported_by': 'تم الإبلاغ بواسطة',
      'analytics': 'التحليلات',
      'top_issue_types': 'أهم أنواع المشاكل',
      'internal_notes': 'ملاحظات داخلية',
      'chat_with_citizen': 'محادثة مع المواطن',
      // Dynamic report titles/locations (mock data)
      'Pothole': 'حفرة',
      'Pothole on Road': 'حفرة في الطريق',
      'Damaged Sidewalk': 'رصيف متضرر',
      'Garbage Overflow': 'تراكم القمامة',
      'Al Malqa, Riyadh': 'الملقا، الرياض',
      'Al Nakheel, Riyadh': 'النخيل، الرياض',
      // Both spellings (Fahd/Fahad) to match mock data + any future variants
      'King Fahd Road, Riyadh': 'طريق الملك فهد، الرياض',
      'King Fahad Road, Riyadh': 'طريق الملك فهد، الرياض',
      'A dangerous pothole on the main road causing traffic issues':
          'حفرة خطيرة تؤثر على السائقين والمشاة، وتتطلب إصلاحًا فوريًا لمنع الحوادث',
      // Rewards (mock data)
      'First Report': 'أول بلاغ',
      'Submit your first city issue report': 'قدم أول بلاغ لك',
      'Active Reporter': 'مبلغ نشط',
      'Submit 5 reports': 'قدم 5 بلاغات',
      'Dedicated Reporter': 'مبلغ ملتزم',
      'Submit 10 reports': 'قدم ١٠ بلاغات',
      'Point Collector': 'جامع النقاط',
      'Earn 100 points': 'اكسب ١٠٠ نقطة',
      'Point Master': 'محترف النقاط',
      'Earn 500 points': 'اكسب ٥٠٠ نقطة',
      'Category Explorer': 'مستكشف الفئات',
      'Report issues in all categories': 'ابلغ عن المشكلات في جميع الفئات',
      'Report': 'البلاغ',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }

  bool get isRTL => locale.languageCode == 'ar';
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
