import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../data/mock_data.dart';
import '../services/citizen_profile_service.dart';
import '../utils/national_id_utils.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    Future.microtask(_restoreFirebaseCitizenSession);
  }

  final CitizenProfileService _profileService = CitizenProfileService();

  User? _currentUser;
  bool _isLoading = false;
  /// Citizen session backed by Firebase Auth + Firestore.
  bool _firebaseCitizenSession = false;
  /// Cleared on each login attempt; set when citizen login fails.
  String? authError;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  bool get isCitizen => _currentUser?.role == UserRole.citizen;
  bool get isAuthority => _currentUser?.role == UserRole.authority;

  bool get isSaudiCitizen =>
      _currentUser?.role == UserRole.citizen &&
      _currentUser?.residency == CitizenResidency.citizen;

  bool get isResident =>
      _currentUser?.role == UserRole.citizen &&
      _currentUser?.residency == CitizenResidency.resident;

  /// True when citizen still needs 4-digit OTP (or legacy Firebase link verification).
  bool get needsCitizenEmailVerification {
    if (!isCitizen || _currentUser == null) return false;
    final fu = fb.FirebaseAuth.instance.currentUser;
    if (fu == null) return false;
    if (fu.emailVerified || _currentUser!.emailVerifiedByOtp) return false;
    return true;
  }

  Future<void> _restoreFirebaseCitizenSession() async {
    final cred = fb.FirebaseAuth.instance.currentUser;
    if (cred == null) return;
    try {
      await cred.reload();
      final uid = fb.FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final profile = await _profileService.fetchProfile(uid);
      if (profile != null) {
        _currentUser = profile;
        _firebaseCitizenSession = true;
        notifyListeners();
      }
    } catch (_) {
      // Firestore unavailable or rules; leave logged out
    }
  }

  Future<bool> login(
    String identifier,
    String password, {
    UserRole? role,
  }) async {
    _isLoading = true;
    notifyListeners();

    authError = null;
    try {
      if (role == UserRole.authority) {
        // Authority: Firebase email/password + allowlist check in Firestore.
        await fb.FirebaseAuth.instance.signOut();
        _firebaseCitizenSession = false;

        final email = identifier.trim();
        if (email.isEmpty || !email.contains('@')) {
          authError = 'Enter a valid email address.';
          _isLoading = false;
          notifyListeners();
          return false;
        }
        if (password.isEmpty) {
          authError = 'Enter your password.';
          _isLoading = false;
          notifyListeners();
          return false;
        }

        final cred = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        final uid = cred.user?.uid;
        if (uid == null) {
          await fb.FirebaseAuth.instance.signOut();
          authError = 'Login failed';
          _isLoading = false;
          notifyListeners();
          return false;
        }

        final authorityDoc = await FirebaseFirestore.instance
            .collection('authorities')
            .doc(uid)
            .get();

        if (!authorityDoc.exists) {
          await fb.FirebaseAuth.instance.signOut();
          authError = 'This account is not authorized for Authority login.';
          _isLoading = false;
          notifyListeners();
          return false;
        }

        final data = authorityDoc.data() ?? <String, dynamic>{};
        final fullName = (data['fullName'] as String?)?.trim();
        final phone = (data['phone'] as String?)?.trim();
        final nationalId = (data['nationalId'] as String?)?.trim();

        _currentUser = User(
          id: uid,
          fullName: (fullName != null && fullName.isNotEmpty)
              ? fullName
              : 'Authority User',
          nationalId: nationalId ?? '',
          phone: phone ?? '',
          email: email,
          password: '',
          role: UserRole.authority,
          emailVerifiedByOtp: true,
        );
        _isLoading = false;
        notifyListeners();
        return true;
      }

      // Citizen: National ID / Iqama + password
      final idErr = NationalIdUtils.validateTenDigitId(identifier);
      if (idErr != null) {
        authError = idErr;
        _isLoading = false;
        notifyListeners();
        return false;
      }
      final digits = NationalIdUtils.digitsOnly(identifier);
      final loginEmail = await _profileService.getLoginEmailForNationalId(digits);
      if (loginEmail == null) {
        authError = 'No account found for this National ID / Iqama. Please sign up.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final cred = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
        email: loginEmail,
        password: password,
      );

      final profile = await _profileService.fetchProfile(cred.user!.uid);
      if (profile == null) {
        await fb.FirebaseAuth.instance.signOut();
        authError = 'Profile not found. Please sign up first.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentUser = profile;
      _firebaseCitizenSession = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } on fb.FirebaseAuthException catch (e) {
      authError = e.code == 'invalid-credential' || e.code == 'wrong-password'
          ? 'Invalid National ID / Iqama or password'
          : (e.message ?? 'Login failed');
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      authError = 'Login failed';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<String?> signUp({
    required String fullName,
    required String nationalId,
    required String phone,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    authError = null;
    notifyListeners();

    try {
      final idErr = NationalIdUtils.validateTenDigitId(nationalId);
      if (idErr != null) {
        _isLoading = false;
        notifyListeners();
        return idErr;
      }

      final digits = NationalIdUtils.digitsOnly(nationalId);
      final residency = NationalIdUtils.isSaudiCitizenDigits(digits)
          ? CitizenResidency.citizen
          : CitizenResidency.resident;

      final loginEmail = email.trim();

      final cred = await fb.FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: loginEmail,
        password: password,
      );

      final uid = cred.user!.uid;
      final newUser = User(
        id: uid,
        fullName: fullName.trim(),
        nationalId: digits,
        phone: phone.trim(),
        email: loginEmail,
        password: '',
        role: UserRole.citizen,
        residency: residency,
        emailVerifiedByOtp: false,
        points: 0,
        level: 1,
      );

      try {
        await _profileService.createCitizenProfileAndNationalIdIndex(
          uid: uid,
          nationalDigits: digits,
          loginEmail: loginEmail,
          user: newUser,
        );
      } on NationalIdAlreadyRegistered catch (_) {
        await cred.user?.delete();
        _isLoading = false;
        notifyListeners();
        return 'This National ID / Iqama is already registered';
      } catch (_) {
        await cred.user?.delete();
        rethrow;
      }

      // Firebase sends a verification link to Gmail/inbox; user taps link → emailVerified becomes true after reload().
      try {
        await cred.user?.sendEmailVerification();
      } catch (_) {
        // User can tap Resend on the verify screen.
      }

      _currentUser = newUser;
      _firebaseCitizenSession = true;
      _isLoading = false;
      notifyListeners();
      return null;
    } on fb.FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return _signUpAuthErrorMessage(e);
    } on FirebaseException catch (e) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        debugPrint('signUp FirebaseException: ${e.code} ${e.message}');
      }
      return _signUpFirestoreOrCoreErrorMessage(e);
    } catch (e, st) {
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        debugPrint('signUp error: $e\n$st');
      }
      return 'Sign up failed. Please check your internet connection and try again.';
    }
  }

  String _signUpAuthErrorMessage(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered. Try logging in instead.';
      case 'weak-password':
        return 'Password is too weak (use at least 6 characters)';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is disabled. In Firebase Console: Authentication → Sign-in method → enable Email/Password.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      default:
        return e.message ?? 'Sign up failed (${e.code})';
    }
  }

  String _signUpFirestoreOrCoreErrorMessage(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Firestore blocked this save (permission denied). In Firebase Console → Firestore → Rules: paste your project’s firestore.rules file, then click Publish.';
      case 'unavailable':
      case 'deadline-exceeded':
        return 'Service temporarily unavailable. Try again in a moment.';
      default:
        if (e.plugin == 'cloud_firestore') {
          return 'Could not save profile: ${e.message ?? e.code}';
        }
        return e.message ?? 'Sign up failed (${e.code})';
    }
  }

  Future<void> refreshCitizenProfile() async {
    final user = fb.FirebaseAuth.instance.currentUser;
    if (user == null || !_firebaseCitizenSession) return;
    await user.reload();
    final uid = fb.FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final p = await _profileService.fetchProfile(uid);
    if (p != null) {
      _currentUser = p;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (_firebaseCitizenSession) {
      await fb.FirebaseAuth.instance.signOut();
      _firebaseCitizenSession = false;
    }
    _currentUser = null;
    notifyListeners();
  }

  /// Sends Firebase password-reset email using the account linked to [nationalId].
  /// Returns `null` on success, or an error message.
  Future<String?> sendCitizenPasswordResetEmail(String nationalId) async {
    final idErr = NationalIdUtils.validateTenDigitId(nationalId);
    if (idErr != null) return idErr;
    final digits = NationalIdUtils.digitsOnly(nationalId);
    final loginEmail = await _profileService.getLoginEmailForNationalId(digits);
    if (loginEmail == null) {
      return 'No account found for this National ID / Iqama. Please sign up.';
    }
    try {
      await fb.FirebaseAuth.instance.sendPasswordResetEmail(email: loginEmail);
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return _passwordResetAuthMessage(e);
    } catch (_) {
      return 'Could not send reset email. Check your connection and try again.';
    }
  }

  /// Sends Firebase password-reset email to [email] (authority accounts).
  /// Returns `null` on success, or an error message.
  Future<String?> sendAuthorityPasswordResetEmail(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) {
      return 'Enter a valid email address.';
    }
    try {
      await fb.FirebaseAuth.instance.sendPasswordResetEmail(email: trimmed);
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return _passwordResetAuthMessage(e);
    } catch (_) {
      return 'Could not send reset email. Check your connection and try again.';
    }
  }

  String _passwordResetAuthMessage(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found for this email.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      default:
        return e.message ?? 'Could not send reset email (${e.code})';
    }
  }

  Future<void> updateUser(User updatedUser) async {
    if (_currentUser == null) return;

    if (_firebaseCitizenSession && updatedUser.role == UserRole.citizen) {
      await _profileService.saveProfile(updatedUser.id, updatedUser);
    } else {
      final index = mockUsers.indexWhere((u) => u.id == updatedUser.id);
      if (index != -1) {
        mockUsers[index] = updatedUser;
      }
    }
    _currentUser = updatedUser;
    notifyListeners();
  }
}
