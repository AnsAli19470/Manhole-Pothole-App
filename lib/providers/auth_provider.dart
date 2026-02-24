import 'package:flutter/material.dart';
import '../models/user.dart';
import '../data/mock_data.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  bool get isCitizen => _currentUser?.role == UserRole.citizen;
  bool get isAuthority => _currentUser?.role == UserRole.authority;

  Future<bool> login(
    String identifier,
    String password, {
    UserRole? role,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1)); // Simulate API call

    // FOR TESTING: Allow any login without validation
    try {
      User? user;
      if (role == UserRole.authority) {
        // Try to find existing authority user, or create a test one
        try {
          user = mockUsers.firstWhere((u) => u.role == UserRole.authority);
        } catch (e) {
          // Create a test authority user
          user = User(
            id: 'test_authority',
            fullName: 'Test Authority',
            nationalId: identifier,
            phone: '+966500000000',
            email: identifier.contains('@')
                ? identifier
                : '$identifier@test.com',
            password: password,
            role: UserRole.authority,
          );
          mockUsers.add(user);
        }
      } else {
        // Try to find existing citizen user, or create a test one
        try {
          user = mockUsers.firstWhere((u) => u.role == UserRole.citizen);
        } catch (e) {
          // Create a test citizen user
          user = User(
            id: 'test_citizen_${DateTime.now().millisecondsSinceEpoch}',
            fullName: identifier.isNotEmpty ? identifier : 'Test User',
            nationalId: identifier.isNotEmpty ? identifier : '1234567890',
            phone: '+966501234567',
            email: identifier.contains('@')
                ? identifier
                : '$identifier@test.com',
            password: password,
            role: UserRole.citizen,
            points: 50,
            level: 1,
          );
          mockUsers.add(user);
        }
      }

      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      // Fallback: Create a test user anyway
      final testUser = User(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}',
        fullName: identifier.isNotEmpty ? identifier : 'Test User',
        nationalId: identifier.isNotEmpty ? identifier : '1234567890',
        phone: '+966501234567',
        email: identifier.contains('@') ? identifier : '$identifier@test.com',
        password: password,
        role: role ?? UserRole.citizen,
        points: 50,
        level: 1,
      );
      mockUsers.add(testUser);
      _currentUser = testUser;
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String nationalId,
    required String phone,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1)); // Simulate API call

    try {
      final newUser = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        fullName: fullName,
        nationalId: nationalId,
        phone: phone,
        email: email,
        password: password,
        role: UserRole.citizen,
        points: 0,
        level: 1,
      );

      mockUsers.add(newUser);
      _currentUser = newUser;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  void updateUser(User updatedUser) {
    final index = mockUsers.indexWhere((u) => u.id == updatedUser.id);
    if (index != -1) {
      mockUsers[index] = updatedUser;
      _currentUser = updatedUser;
      notifyListeners();
    }
  }
}
