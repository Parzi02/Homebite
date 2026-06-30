import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService.instance;

  String? _businessName;
  String? get businessName => _businessName;

  User? get user => _authService.currentUser;
  Stream<User?> get authStateChanges => _authService.authStateChanges;

  AuthProvider() {
    _authService.authStateChanges.listen((User? user) {
      if (user != null) {
        _fetchCookProfile(user.uid);
      } else {
        _businessName = null;
        notifyListeners();
      }
    });
  }

  Future<void> _fetchCookProfile(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('cooks')
          .doc(uid)
          .get();
      if (doc.exists) {
        final data = doc.data();
        _businessName = data?['businessName'] ?? 'My Kitchen';
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    }
  }

  // --- Sign Up (Email) ---
  Future<UserCredential> signUp({
    required String email,
    required String password,
    String? businessName,
  }) async {
    final credential = await _authService.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user != null) {
      await _ensureProfileExists(credential.user!, businessName: businessName);
    }
    return credential;
  }

  // --- Sign In (Email) ---
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _authService.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // --- Sign In (Google) ---
  Future<UserCredential> signInWithGoogle() async {
    final credential = await _authService.signInWithGoogle();
    if (credential.user != null) {
      // Create a profile if it's a new Google user
      await _ensureProfileExists(
        credential.user!,
        businessName: credential.user!.displayName ?? 'Google Kitchen',
      );
    }
    return credential;
  }

  // --- Sign In (Anonymous) ---
  Future<UserCredential> signInAnonymously() async {
    final credential = await _authService.signInAnonymously();
    if (credential.user != null) {
      // Create a temporary profile for the guest
      await _ensureProfileExists(
        credential.user!,
        businessName: 'Guest Kitchen',
      );
    }
    return credential;
  }

  // Helper to create Firestore profile if missing
  Future<void> _ensureProfileExists(User user, {String? businessName}) async {
    await FirestoreService.instance.createCookProfile(
      user: user,
      businessName: businessName ?? 'My Kitchen',
    );
    _businessName = businessName;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _businessName = null;
    notifyListeners();
  }
}
