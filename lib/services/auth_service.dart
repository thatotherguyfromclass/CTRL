// ignore_for_file: use_build_context_synchronously

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  //SIGN UP
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;

      if (user == null) {
        throw FirebaseAuthException(
          code: 'unknown',
          message: 'User creation failed.',
        );
      }

      // Set display name
      await user.updateDisplayName(name);

      // Send verification email
      await user.sendEmailVerification();

      // Save user info in Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'fullName': name,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        'level': 1,
        'xp': 0,
        'streaks': {}, // empty map for habits
      });

      _showSnackBar(
        context,
        'Account created! Please verify your email before logging in.\n(Check your spam folder)',
        Colors.amber,
      );

      // Sign out immediately after signup to prevent access before verification
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      String message = _handleAuthError(e);
      _showSnackBar(context, message, Colors.redAccent);
    } catch (e) {
      _showSnackBar(
        context,
        'An unexpected error occurred. Please try again.',
        Colors.redAccent,
      );
    }
  }

  //LOGIN
  Future<void> login({
    required String email,
    required String password,
    required BuildContext context,
    required VoidCallback onSuccess,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;

      if (user != null && !user.emailVerified) {
        await _auth.signOut();
        _showSnackBar(
          context,
          'Please verify your email before logging in.\n(Check your spam folder)',
          Colors.orangeAccent,
        );
        return;
      }

      // Success — go to next screen
      onSuccess();
    } on FirebaseAuthException catch (e) {
      String message = _handleAuthError(e);
      _showSnackBar(context, message, Colors.redAccent);
    }
  }

  //LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }

  //Handle Firebase error messages cleanly
  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-not-found':
        return 'No account found with that email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }

  //SnackBar
  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
