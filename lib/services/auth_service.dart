import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user_model.dart';
import '../utils/app_constants.dart';
import 'database_service.dart';

class AuthService extends ChangeNotifier {
  static final AuthService instance = AuthService._internal();
  factory AuthService() => instance;
  AuthService._internal();

  User? _currentUser;
  bool _isLoggedIn = false;
  bool _isInitialized = false;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get isInitialized => _isInitialized;

  // Role-based access helpers
  UserRole get currentRole => _currentUser?.role ?? UserRole.guest;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get isCSC => _currentUser?.role == UserRole.csc;
  bool get isFarmer => _currentUser?.role == UserRole.farmer;
  bool get isGuest => _currentUser?.role == UserRole.guest;
  bool get hasFullAccess => isAdmin;
  bool get canManageUsers => isAdmin || isCSC;
  bool get canAccessPortals => true; // All roles can access portals
  bool get canUseChat => !isGuest; // Guests can browse but not chat
  bool get canCheckEligibility => !isGuest;

  // Initialize auth service
  Future<void> initialize() async {
    try {
      print('AuthService: Initializing...');
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(AppConstants.keyUserProfile);

      print(
          'AuthService: Stored user data: ${userJson != null ? 'Found' : 'Not found'}');

      if (userJson != null) {
        try {
          final userData = jsonDecode(userJson);
          _currentUser = User.fromJson(userData);
          _isLoggedIn = true;
          print(
              'AuthService: User loaded successfully - ${_currentUser?.email}');
        } catch (e) {
          print('AuthService: Error parsing stored user data: $e');
          // Clear corrupted data
          await prefs.remove(AppConstants.keyUserProfile);
        }
      }

      // If no user found in preferences, try to create default admin user
      if (_currentUser == null) {
        await _ensureDefaultUsers();
      }

      _isInitialized = true;
      notifyListeners();
      print('AuthService: Initialization complete - isLoggedIn: $_isLoggedIn');
    } catch (e) {
      print('Error initializing auth service: $e');
      _isInitialized = true;
      notifyListeners();
    }
  }

  // Ensure default users exist for testing
  Future<void> _ensureDefaultUsers() async {
    try {
      print('AuthService: Ensuring default users exist...');

      // Create default admin user
      final adminUser = User(
        id: 'admin_001',
        name: 'Admin User',
        email: 'admin@csp.gov.in',
        phone: '+91-9999999999',
        passwordHash: _hashPassword('admin123'),
        village: 'Government Office',
        district: 'Andhra Pradesh',
        state: 'Andhra Pradesh',
        preferredLanguage: 'en',
        isVerified: true,
        registrationDate: DateTime.now(),
        lastLoginDate: DateTime.now(),
        role: UserRole.admin,
      );

      // Create default CSC / Volunteer user
      final cscUser = User(
        id: 'csc_001',
        name: 'CSC Operator',
        email: 'csc@csp.gov.in',
        phone: '+91-7777777777',
        passwordHash: _hashPassword('csc123'),
        village: 'Service Center',
        district: 'Vijayawada',
        state: 'Andhra Pradesh',
        preferredLanguage: 'te',
        isVerified: true,
        registrationDate: DateTime.now(),
        lastLoginDate: DateTime.now(),
        role: UserRole.csc,
      );

      // Create default test farmer user
      final testUser = User(
        id: 'user_001',
        name: 'Test Farmer',
        email: 'user@test.com',
        phone: '+91-8888888888',
        passwordHash: _hashPassword('user123'),
        village: 'Test Village',
        district: 'Test District',
        state: 'Andhra Pradesh',
        preferredLanguage: 'te',
        isVerified: true,
        registrationDate: DateTime.now(),
        lastLoginDate: DateTime.now(),
        role: UserRole.farmer,
      );

      // Save users to appropriate storage
      await _saveUserToDatabase(adminUser);
      await _saveUserToDatabase(cscUser);
      await _saveUserToDatabase(testUser);

      print('AuthService: Default users created successfully');
    } catch (e) {
      print('AuthService: Error creating default users: $e');
    }
  }

  // Hash password
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Validate email format
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Validate password strength
  Map<String, dynamic> validatePassword(String password) {
    final errors = <String>[];

    if (password.length < 8) {
      errors.add('Password must be at least 8 characters long');
    }

    if (!password.contains(RegExp(r'[A-Z]'))) {
      errors.add('Password must contain at least one uppercase letter');
    }

    if (!password.contains(RegExp(r'[a-z]'))) {
      errors.add('Password must contain at least one lowercase letter');
    }

    if (!password.contains(RegExp(r'[0-9]'))) {
      errors.add('Password must contain at least one number');
    }

    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      errors.add('Password must contain at least one special character');
    }

    return {
      'isValid': errors.isEmpty,
      'errors': errors,
      'strength': _calculatePasswordStrength(password),
    };
  }

  // Calculate password strength
  String _calculatePasswordStrength(String password) {
    int score = 0;

    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[a-z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score++;

    if (score <= 2) return 'Weak';
    if (score <= 4) return 'Medium';
    return 'Strong';
  }

  // Guest login - no credentials needed
  Future<Map<String, dynamic>> loginAsGuest() async {
    try {
      print('AuthService: Guest login');

      final guestUser = User(
        id: 'guest_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Guest User',
        email: 'guest@local',
        phone: '0000000000',
        passwordHash: '',
        village: '',
        district: '',
        state: 'Andhra Pradesh',
        preferredLanguage: 'en',
        isVerified: false,
        registrationDate: DateTime.now(),
        lastLoginDate: DateTime.now(),
        role: UserRole.guest,
      );

      _currentUser = guestUser;
      _isLoggedIn = true;

      await _saveUserToPreferences(guestUser);
      notifyListeners();

      print('AuthService: Guest login successful');
      return {
        'success': true,
        'message': 'Welcome! Browsing as guest.',
        'user': guestUser,
      };
    } catch (e) {
      print('AuthService: Guest login error: $e');
      return {'success': false, 'message': 'Guest login failed.'};
    }
  }

  // Register new user
  Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    String? village,
    String? district,
    String? state,
    String? preferredLanguage,
    UserRole role = UserRole.farmer,
  }) async {
    try {
      // Validate inputs
      if (name.trim().isEmpty) {
        return {'success': false, 'message': 'Name is required'};
      }

      if (!_isValidEmail(email)) {
        return {'success': false, 'message': 'Invalid email format'};
      }

      if (phone.length < 10) {
        return {'success': false, 'message': 'Invalid phone number'};
      }

      if (password != confirmPassword) {
        return {'success': false, 'message': 'Passwords do not match'};
      }

      final passwordValidation = validatePassword(password);
      if (!passwordValidation['isValid']) {
        return {
          'success': false,
          'message': 'Password validation failed',
          'errors': passwordValidation['errors']
        };
      }

      // Check if user already exists
      final existingUser = await _getUserByEmail(email);
      if (existingUser != null) {
        return {
          'success': false,
          'message': 'User already exists with this email'
        };
      }

      // Create new user
      final user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name.trim(),
        email: email.trim().toLowerCase(),
        phone: phone.trim(),
        passwordHash: _hashPassword(password),
        village: village?.trim(),
        district: district?.trim(),
        state: state?.trim() ?? 'Andhra Pradesh',
        preferredLanguage: preferredLanguage ?? 'en',
        isVerified: false,
        registrationDate: DateTime.now(),
        lastLoginDate: DateTime.now(),
        role: role,
      );

      // Save user to database
      await _saveUserToDatabase(user);

      // Set as current user
      _currentUser = user;
      _isLoggedIn = true;

      // Save to shared preferences
      await _saveUserToPreferences(user);

      notifyListeners();

      return {
        'success': true,
        'message': 'Registration successful',
        'user': user
      };
    } catch (e) {
      print('Error registering user: $e');
      return {
        'success': false,
        'message': 'Registration failed. Please try again.'
      };
    }
  }

  // Login user
  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      print('AuthService: Login attempt for email: $email');

      if (!_isValidEmail(email)) {
        print('AuthService: Invalid email format');
        return {'success': false, 'message': 'Invalid email format'};
      }

      if (password.isEmpty) {
        print('AuthService: Empty password');
        return {'success': false, 'message': 'Password is required'};
      }

      // Get user from database
      final user = await _getUserByEmail(email.trim().toLowerCase());
      print(
          'AuthService: User lookup result: ${user != null ? 'Found' : 'Not found'}');

      if (user == null) {
        print('AuthService: User not found, trying to create default users...');
        await _ensureDefaultUsers();

        // Try again after creating default users
        final retryUser = await _getUserByEmail(email.trim().toLowerCase());
        if (retryUser == null) {
          return {
            'success': false,
            'message': 'User not found. Please check your credentials.'
          };
        }
        return await _performLogin(retryUser, password);
      }

      return await _performLogin(user, password);
    } catch (e) {
      print('Error logging in user: $e');
      return {'success': false, 'message': 'Login failed. Please try again.'};
    }
  }

  // Perform actual login with user object
  Future<Map<String, dynamic>> _performLogin(User user, String password) async {
    try {
      // Verify password
      final hashedPassword = _hashPassword(password);
      print('AuthService: Password verification for user: ${user.email}');

      if (user.passwordHash != hashedPassword) {
        print('AuthService: Password mismatch');
        return {'success': false, 'message': 'Invalid password'};
      }

      print('AuthService: Password verified successfully');

      // Update last login date
      final updatedUser = user.copyWith(lastLoginDate: DateTime.now());
      await _updateUserInDatabase(updatedUser);

      // Set as current user
      _currentUser = updatedUser;
      _isLoggedIn = true;

      // Save to shared preferences for persistence
      await _saveUserToPreferences(updatedUser);

      notifyListeners();

      print('AuthService: Login successful for ${updatedUser.email}');
      return {
        'success': true,
        'message': 'Login successful',
        'user': updatedUser
      };
    } catch (e) {
      print('AuthService: Error in _performLogin: $e');
      return {'success': false, 'message': 'Login failed. Please try again.'};
    }
  }

  // Change password
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      if (_currentUser == null) {
        return {'success': false, 'message': 'User not logged in'};
      }

      // Verify current password
      final hashedCurrentPassword = _hashPassword(currentPassword);
      if (_currentUser!.passwordHash != hashedCurrentPassword) {
        return {'success': false, 'message': 'Current password is incorrect'};
      }

      if (newPassword != confirmPassword) {
        return {'success': false, 'message': 'New passwords do not match'};
      }

      final passwordValidation = validatePassword(newPassword);
      if (!passwordValidation['isValid']) {
        return {
          'success': false,
          'message': 'Password validation failed',
          'errors': passwordValidation['errors']
        };
      }

      // Update password
      final updatedUser = _currentUser!.copyWith(
        passwordHash: _hashPassword(newPassword),
      );

      await _updateUserInDatabase(updatedUser);
      _currentUser = updatedUser;
      await _saveUserToPreferences(updatedUser);

      notifyListeners();

      return {'success': true, 'message': 'Password changed successfully'};
    } catch (e) {
      print('Error changing password: $e');
      return {'success': false, 'message': 'Failed to change password'};
    }
  }

  // Logout user
  Future<void> logout() async {
    try {
      print('AuthService: Logging out user: ${_currentUser?.email}');

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.keyUserProfile);

      _currentUser = null;
      _isLoggedIn = false;

      notifyListeners();
      print('AuthService: Logout completed successfully');
    } catch (e) {
      print('Error logging out: $e');
    }
  }

  // Clear all authentication data (for debugging)
  Future<void> clearAllAuthData() async {
    try {
      print('AuthService: Clearing all authentication data');

      final prefs = await SharedPreferences.getInstance();

      // Clear current user session
      await prefs.remove(AppConstants.keyUserProfile);

      // Clear all stored user accounts
      final keys = prefs.getKeys();
      for (final key in keys) {
        if (key.startsWith('user_')) {
          await prefs.remove(key);
        }
      }

      _currentUser = null;
      _isLoggedIn = false;

      notifyListeners();
      print('AuthService: All authentication data cleared');
    } catch (e) {
      print('Error clearing auth data: $e');
    }
  }

  // Get all registered users (for debugging/admin purposes)
  Future<List<User>> getAllUsers() async {
    try {
      final users = <User>[];

      if (kIsWeb) {
        final prefs = await SharedPreferences.getInstance();
        final keys = prefs.getKeys();

        for (final key in keys) {
          if (key.startsWith('user_')) {
            final userJson = prefs.getString(key);
            if (userJson != null) {
              try {
                users.add(User.fromJson(jsonDecode(userJson)));
              } catch (e) {
                print('Error parsing user data for key $key: $e');
              }
            }
          }
        }
      } else {
        final db = await DatabaseService.instance.database;
        if (db != null) {
          final result = await db.query('users');
          for (final userMap in result) {
            try {
              users.add(User.fromJson(userMap));
            } catch (e) {
              print('Error parsing user data: $e');
            }
          }
        }
      }

      print('AuthService: Found ${users.length} registered users');
      return users;
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  // Update user profile
  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? phone,
    String? village,
    String? district,
    String? state,
    String? preferredLanguage,
  }) async {
    try {
      if (_currentUser == null) {
        return {'success': false, 'message': 'User not logged in'};
      }

      final updatedUser = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        phone: phone ?? _currentUser!.phone,
        village: village ?? _currentUser!.village,
        district: district ?? _currentUser!.district,
        state: state ?? _currentUser!.state,
        preferredLanguage: preferredLanguage ?? _currentUser!.preferredLanguage,
      );

      await _updateUserInDatabase(updatedUser);
      _currentUser = updatedUser;
      await _saveUserToPreferences(updatedUser);

      notifyListeners();

      return {'success': true, 'message': 'Profile updated successfully'};
    } catch (e) {
      print('Error updating profile: $e');
      return {'success': false, 'message': 'Failed to update profile'};
    }
  }

  // Private helper methods
  Future<User?> _getUserByEmail(String email) async {
    try {
      print('AuthService: Looking up user by email: $email');

      if (kIsWeb) {
        // For web, use SharedPreferences as fallback
        final prefs = await SharedPreferences.getInstance();
        final userJson = prefs.getString('user_$email');
        if (userJson != null) {
          print('AuthService: User found in web storage');
          return User.fromJson(jsonDecode(userJson));
        }
        print('AuthService: User not found in web storage');
        return null;
      } else {
        // For mobile, use database
        final db = await DatabaseService.instance.database;
        if (db == null) {
          print('AuthService: Database not available');
          // Fallback to SharedPreferences if database is not available
          final prefs = await SharedPreferences.getInstance();
          final userJson = prefs.getString('user_$email');
          if (userJson != null) {
            print('AuthService: User found in SharedPreferences fallback');
            return User.fromJson(jsonDecode(userJson));
          }
          return null;
        }

        final result = await db.query(
          'users',
          where: 'email = ?',
          whereArgs: [email],
        );

        if (result.isNotEmpty) {
          print('AuthService: User found in database');
          return User.fromJson(result.first);
        }

        print(
            'AuthService: User not found in database, checking SharedPreferences');
        // Also check SharedPreferences as backup
        final prefs = await SharedPreferences.getInstance();
        final userJson = prefs.getString('user_$email');
        if (userJson != null) {
          print('AuthService: User found in SharedPreferences backup');
          return User.fromJson(jsonDecode(userJson));
        }

        print('AuthService: User not found anywhere');
        return null;
      }
    } catch (e) {
      print('Error getting user by email: $e');
      return null;
    }
  }

  Future<void> _saveUserToDatabase(User user) async {
    try {
      print('AuthService: Saving user to database: ${user.email}');

      if (kIsWeb) {
        // For web, save to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_${user.email}', jsonEncode(user.toJson()));
        print('AuthService: User saved to web storage');
      } else {
        // For mobile, try to save to database first
        try {
          final db = await DatabaseService.instance.database;
          if (db != null) {
            await db.insert(
              'users',
              user.toJson(),
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
            print('AuthService: User saved to database');
          }
        } catch (e) {
          print('AuthService: Error saving to database: $e');
        }

        // Always also save to SharedPreferences as backup
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_${user.email}', jsonEncode(user.toJson()));
        print('AuthService: User saved to SharedPreferences backup');
      }
    } catch (e) {
      print('Error saving user to database: $e');
    }
  }

  Future<void> _updateUserInDatabase(User user) async {
    try {
      print('AuthService: Updating user in database: ${user.email}');

      if (kIsWeb) {
        // For web, update in SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_${user.email}', jsonEncode(user.toJson()));
        print('AuthService: User updated in web storage');
      } else {
        // For mobile, try to update in database first
        try {
          final db = await DatabaseService.instance.database;
          if (db != null) {
            await db.update(
              'users',
              user.toJson(),
              where: 'id = ?',
              whereArgs: [user.id],
            );
            print('AuthService: User updated in database');
          }
        } catch (e) {
          print('AuthService: Error updating database: $e');
        }

        // Always also update SharedPreferences as backup
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_${user.email}', jsonEncode(user.toJson()));
        print('AuthService: User updated in SharedPreferences backup');
      }
    } catch (e) {
      print('Error updating user in database: $e');
    }
  }

  Future<void> _saveUserToPreferences(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          AppConstants.keyUserProfile, jsonEncode(user.toJson()));
    } catch (e) {
      print('Error saving user to preferences: $e');
    }
  }
}
