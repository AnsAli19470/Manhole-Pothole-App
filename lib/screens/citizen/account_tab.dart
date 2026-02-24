import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../models/user.dart';
import '../../utils/app_localizations.dart';
import '../../utils/app_theme.dart';

class AccountTab extends StatefulWidget {
  const AccountTab({super.key});

  @override
  State<AccountTab> createState() => _AccountTabState();
}

class _AccountTabState extends State<AccountTab> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _idController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  bool _isEditing = false;
  final DateTime _memberSince = DateTime(2025, 11, 19);

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _idController = TextEditingController(text: user?.nationalId ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.currentUser;
      if (user != null) {
        authProvider.updateUser(
          user.copyWith(
            fullName: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            email: _emailController.text.trim(),
          ),
        );
        setState(() {
          _isEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).translate('save')),
            backgroundColor: AppTheme.primaryGreen,
          ),
        );
      }
    }
  }

  void _handleCancel(User? user) {
    setState(() {
      _isEditing = false;
      _nameController.text = user?.fullName ?? '';
      _phoneController.text = user?.phone ?? '';
      _emailController.text = user?.email ?? '';
    });
  }

  void _toggleEdit() {
    setState(() => _isEditing = !_isEditing);
  }

  void _handleLogout() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.logout();
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final baseTeal = AppTheme.primaryGreen;
    const pageBg = Color(0xFFF4FBF9);
    const cardBg = Color(0xFFEAF5F2);

    final bottomPadding =
        MediaQuery.of(context).viewPadding.bottom +
        kBottomNavigationBarHeight +
        90 + // Space for FAB (centerDocked)
        24;

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(18, 18, 18, bottomPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        localizations.translate('Manage Account'),
                        style: TextStyle(
                          color: baseTeal,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                _buildOuterCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildProfileCard(user, baseTeal, onEditTap: _toggleEdit),
                      const SizedBox(height: 30),
                      _buildInfoCard(
                        icon: Icons.person,
                        label: localizations.translate(
                          _isEditing ? 'name' : 'full_name',
                        ),
                        value: _nameController.text,
                        baseTeal: baseTeal,
                        cardBg: cardBg,
                        isEditable: _isEditing,
                        controller: _nameController,
                        keyboardType: TextInputType.name,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return '';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      _buildInfoCard(
                        icon: Icons.badge,
                        label: localizations.translate('national_id'),
                        value: _idController.text,
                        baseTeal: baseTeal,
                        cardBg: cardBg,
                        isEditable: false,
                        controller: _idController,
                      ),
                      const SizedBox(height: 12),
                      _buildInfoCard(
                        icon: Icons.phone,
                        label: localizations.translate('phone_number'),
                        value: _phoneController.text,
                        baseTeal: baseTeal,
                        cardBg: cardBg,
                        isEditable: _isEditing,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (!_isEditing) return null;
                          if (value == null || value.trim().isEmpty) {
                            return '';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildInfoCard(
                        icon: Icons.email,
                        label: localizations.translate('email'),
                        value: _emailController.text,
                        baseTeal: baseTeal,
                        cardBg: cardBg,
                        isEditable: _isEditing,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (!_isEditing) return null;
                          if (value == null || value.trim().isEmpty) {
                            return '';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      if (_isEditing) ...[
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 44,
                                child: ElevatedButton.icon(
                                  onPressed: _handleSave,
                                  icon: const Icon(Icons.check, size: 18),
                                  label: Text(localizations.translate('save')),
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
                            const SizedBox(width: 12),
                            Expanded(
                              child: SizedBox(
                                height: 44,
                                child: OutlinedButton.icon(
                                  onPressed: () => _handleCancel(user),
                                  icon: Icon(
                                    Icons.close,
                                    size: 18,
                                    color: baseTeal,
                                  ),
                                  label: Text(
                                    localizations.translate('cancel'),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: baseTeal,
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(
                                      color: Color(0xFFDDE5E7),
                                      width: 1.2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                      ],
                      _buildInfoCard(
                        icon: Icons.person_outline,
                        label: localizations.translate('account_type'),
                        value: localizations.translate(
                          (user?.role.name ?? 'citizen') == 'authority'
                              ? 'authority'
                              : 'citizen',
                        ),
                        baseTeal: baseTeal,
                        cardBg: cardBg,
                        isEditable: false,
                      ),
                      const SizedBox(height: 12),
                      _buildInfoCard(
                        icon: Icons.calendar_month,
                        label: localizations.translate('member_since'),
                        value: _formatMemberSince(
                          localizations.locale.languageCode,
                        ),
                        baseTeal: baseTeal,
                        cardBg: cardBg,
                        isEditable: false,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: _handleLogout,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red,
                            padding: EdgeInsets.zero,
                          ),
                          child: Center(
                            child: Text(localizations.translate('logout')),
                          ),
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
    );
  }

  Widget _buildProfileCard(
    dynamic user,
    Color baseTeal, {
    required VoidCallback onEditTap,
  }) {
    final name = (user?.fullName ?? '').toString();
    final email = (user?.email ?? '').toString();
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'U';

    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 16,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 28,
            backgroundColor: baseTeal,
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty ? '-' : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: baseTeal,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                email.isEmpty ? '-' : email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: onEditTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(Icons.edit, color: baseTeal, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildOuterCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDDE5E7), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: child,
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color baseTeal,
    required Color cardBg,
    required bool isEditable,
    TextEditingController? controller,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDDE5E7), width: 1),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDDE5E7), width: 1),
            ),
            child: Icon(icon, color: baseTeal, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                if (isEditable && controller != null)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: TextFormField(
                      controller: controller,
                      keyboardType: keyboardType,
                      style: TextStyle(
                        color: Color.lerp(baseTeal, Colors.black, 0.25),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                      ),
                      validator: validator,
                      onChanged: (_) => setState(() {}),
                    ),
                  )
                else
                  Text(
                    value.isEmpty ? '-' : value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color.lerp(baseTeal, Colors.black, 0.25),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatMemberSince(String languageCode) {
    const enMonths = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    const arMonths = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];

    final months = languageCode == 'ar' ? arMonths : enMonths;
    final month = months[_memberSince.month - 1];
    if (languageCode == 'ar') {
      return '${_memberSince.day} $month ${_memberSince.year}';
    }
    return '$month ${_memberSince.day}, ${_memberSince.year}';
  }
}
