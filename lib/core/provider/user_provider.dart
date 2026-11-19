import 'package:cryptogram_app/core/data/user.dart' as app_user;
import 'package:cryptogram_app/services/firebase_auth_service.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;



class UserProvider with ChangeNotifier {
  app_user.User? _currentUser;
  bool _isCheckingSession = false;
  bool _isLoading = false;

  app_user.User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  bool get isCheckingSession => _isCheckingSession;

  Null get user => null;

  // Constructor - listen to auth state changes
  UserProvider() {
    // Check if user is already logged in
    _checkInitialAuthState();
    
    // Listen to Firebase Auth state changes
    firebase_auth.FirebaseAuth.instance.authStateChanges().listen((firebaseUser) async {
      if (firebaseUser != null) {
        // User is signed in, get their data from Firestore
        final userData = await FirebaseAuthService.getUserData(firebaseUser.uid);
        _currentUser = userData;
      } else {
        // User is signed out
        _currentUser = null;
      }
      _isCheckingSession = false;
      notifyListeners();
    });
  }

  // Check initial authentication state
  Future<void> _checkInitialAuthState() async {
    _isCheckingSession = true;
    final currentUser = firebase_auth.FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try {
        final userData = await FirebaseAuthService.getUserData(currentUser.uid);
        _currentUser = userData;
      } catch (e) {
        _currentUser = null;
      }
    }
    _isCheckingSession = false;
    notifyListeners();
  }

  // ========================
  // Authentication Methods
  // ========================

  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      final user = await FirebaseAuthService.signInWithEmail(
        email: email,
        password: password,
      );
      
      if (user == null) {
        throw AuthException('Invalid credentials');
      }
      
      _currentUser = user;
      notifyListeners();
    } catch (e) {
      throw AuthException('Login failed: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register({
    required String email, 
    required String password, 
    required String name,
    int skinTone = 1,
    String gender = 'other',
    String avatar = 'default',
  }) async {
    _setLoading(true);
    try {
      final user = await FirebaseAuthService.signUpWithEmail(
        email: email,
        password: password,
        name: name,
        skinTone: skinTone,
        gender: gender,
        avatar: avatar,
      );
      
      if (user == null) {
        throw AuthException('Registration failed');
      }
      
      _currentUser = user;
      notifyListeners();
    } catch (e) {
      throw AuthException('Registration failed: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await FirebaseAuthService.signOut();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      throw AuthException('Logout failed: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> verifyActiveSession() async {
    _isCheckingSession = true;
    // Defer the notifyListeners call to avoid setState during build
    Future.microtask(() => notifyListeners());

    try {
      final currentUser = firebase_auth.FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        // User is logged in with Firebase
        final userData = await FirebaseAuthService.getUserData(currentUser.uid);
        _currentUser = userData;
        _isCheckingSession = false;
        notifyListeners();
        return true;
      } else {
        _isCheckingSession = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isCheckingSession = false;
      notifyListeners();
      return false;
    }
  }

  // Update user profile
  Future<void> updateUser(app_user.User updatedUser) async {
    _setLoading(true);
    try {
      await FirebaseAuthService.updateUserData(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
    } catch (e) {
      throw Exception('Failed to update user: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  // Update user profile (alias for updateUser)
  Future<void> updateProfile(app_user.User updatedUser) async {
    await updateUser(updatedUser);
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await FirebaseAuthService.resetPassword(email);
    } catch (e) {
      throw AuthException('Password reset failed: ${e.toString()}');
    }
  }

  // Add hint coins to user
  Future<void> addHintCoins(int coins) async {
    if (_currentUser != null) {
      final updatedUser = app_user.User(
        id: _currentUser!.id,
        name: _currentUser!.name,
        email: _currentUser!.email,
        skinTone: _currentUser!.skinTone,
        gender: _currentUser!.gender,
        createdAt: _currentUser!.createdAt,
        avatar: _currentUser!.avatar,
        avatarColor: _currentUser!.avatarColor,
        hintCoins: _currentUser!.hintCoins + coins,
      );
      await updateUser(updatedUser);
    }
  }

  // Spend hint coins
  Future<void> spendHintCoins(int coins) async {
    if (_currentUser != null && _currentUser!.hintCoins >= coins) {
      final updatedUser = app_user.User(
        id: _currentUser!.id,
        name: _currentUser!.name,
        email: _currentUser!.email,
        skinTone: _currentUser!.skinTone,
        gender: _currentUser!.gender,
        createdAt: _currentUser!.createdAt,
        avatar: _currentUser!.avatar,
        avatarColor: _currentUser!.avatarColor,
        hintCoins: _currentUser!.hintCoins - coins,
      );
      await updateUser(updatedUser);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
