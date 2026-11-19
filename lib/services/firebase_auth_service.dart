import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:cryptogram_app/core/data/user.dart' as app_user;


class FirebaseAuthService {
  static final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Get current user
  static firebase_auth.User? get currentUser => _auth.currentUser;
  
  // Get auth state changes stream
  static Stream<firebase_auth.User?> get authStateChanges => _auth.authStateChanges();
  
  // Sign up with email and password
  static Future<app_user.User?> signUpWithEmail({
    required String email, 
    required String password,
    required String name,
    int skinTone = 1,
    String gender = 'other',
    String avatar = 'default',
    Color avatarColor = Colors.green,
  }) async {
    try {
      final firebase_auth.UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (result.user != null) {
        // Create user document in Firestore
        final appUser = app_user.User(
          id: null, // Firestore will use document ID instead
          name: name,
          email: email,
          skinTone: skinTone,
          gender: gender,
          createdAt: DateTime.now(),
          avatar: avatar,
          avatarColor: avatarColor,
        );
        
        // Create a map with Firebase UID as the ID
        final userMap = appUser.toMap();
        userMap['firebase_uid'] = result.user!.uid;
        
        await _firestore.collection('users').doc(result.user!.uid).set(userMap);
        
        // Update display name
        await result.user!.updateDisplayName(name);
        
        return appUser;
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }
  
  // Sign in with email and password
  static Future<app_user.User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final firebase_auth.UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (result.user != null) {
        // Get user data from Firestore
        final userDoc = await _firestore.collection('users').doc(result.user!.uid).get();
        
        if (userDoc.exists) {
          return app_user.User.fromMap(userDoc.data()!);
        }
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }
  
  // Sign out
  static Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      rethrow;
    }
  }
  
  // Reset password
  static Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      rethrow;
    }
  }
  
  // Get user data from Firestore
  static Future<app_user.User?> getUserData(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      
      if (userDoc.exists) {
        return app_user.User.fromMap(userDoc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  
  // Update user data in Firestore
  static Future<void> updateUserData(app_user.User user) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        await _firestore.collection('users').doc(currentUser.uid).update(user.toMap());
      } else {
        throw Exception('No authenticated user found');
      }
    } catch (e) {
      rethrow;
    }
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  
  @override
  String toString() => message;
}
