// lib/firebase/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Current user ───────────────────────────────────────────────
  User? get currentUser => _auth.currentUser;

  // ── Register ───────────────────────────────────────────────────
  /// Creates a Firebase Auth user and writes their profile + role
  /// to Cloud Firestore under the 'users' collection.
  Future<String> registerUser({
    required String fullName,
    required String email,
    required String password,
    String role = 'user',      // 'user' | 'admin'
    String phone = '',
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // Hapa tunahifadhi data kwenye Cloud Firestore (Collection: 'users')
      await _firestore.collection('users').doc(cred.user!.uid).set({
        'fullName':  fullName.trim(),
        'email':     email.trim(),
        'phone':     phone.trim(),
        'role':      role,          // 'user' | 'admin'
        'createdAt': FieldValue.serverTimestamp(), // Firestore timestamp
      });

      return 'success';
    } on FirebaseAuthException catch (e) {
      return _authError(e.code);
    } catch (e) {
      return 'Kosa: $e';
    }
  }

  // ── Login ──────────────────────────────────────────────────────
  /// Signs in, reads the user's role from Cloud Firestore,
  /// and returns a map with keys: success, role, fullName, phone.
  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // Tunavuta data kutoka Cloud Firestore collection ya 'users'
      final docSnapshot = await _firestore
          .collection('users')
          .doc(cred.user!.uid)
          .get();

      if (docSnapshot.exists && docSnapshot.data() != null) {
        final data = docSnapshot.data()!;
        return {
          'success':  true,
          'role':     data['role']     ?? 'user',
          'fullName': data['fullName'] ?? '',
          'phone':    data['phone']    ?? '',
          'email':    data['email']    ?? email,
        };
      }

      // Kama document haipo — mchukulie kama user wa kawaida
      return {
        'success': true, 'role': 'user',
        'fullName': '', 'phone': '', 'email': email,
      };
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'error': _authError(e.code)};
    } catch (e) {
      return {'success': false, 'error': 'Kosa: $e'};
    }
  }

  // ── Get current user data ──────────────────────────────────────
  Future<Map<String, dynamic>?> getCurrentUserData() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final docSnapshot = await _firestore.collection('users').doc(user.uid).get();
      if (docSnapshot.exists) {
        return docSnapshot.data();
      }
    } catch (_) {}
    return null;
  }

  // ── Update phone ───────────────────────────────────────────────
  Future<void> updatePhone(String phone) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _firestore.collection('users').doc(user.uid).update({
      'phone': phone.trim(),
    });
  }

  // ── Send Password Reset Email ──────────────────────────────────
  /// Inatuma barua pepe ya kubadili nywila kwa mtumiaji aliyesahau.
  Future<String> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return 'success';
    } on FirebaseAuthException catch (e) {
      return _authError(e.code);
    } catch (e) {
      return 'Kosa: $e';
    }
  }

  // ── Delete User Account ────────────────────────────────────────
  /// Inafuta akaunti ya mtumiaji kutoka Firebase Auth pamoja na Firestore data zake.
  Future<String> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return 'Mtumiaji hajaingia kwenye mfumo';

    try {
      // 1. Futa data ya mtumiaji kutoka Firestore kwanza kabla ya kufuta Auth
      await _firestore.collection('users').doc(user.uid).delete();
      
      // 2. Futa mtumiaji kutoka Firebase Authentication
      await user.delete();
      return 'success';
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return 'Tafadhali ingia upya kwenye programu (Re-authenticate) ili uweze kufuta akaunti yako kwa sababu za kiusalama.';
      }
      return _authError(e.code);
    } catch (e) {
      return 'Kosa: $e';
    }
  }

  // ── Logout ─────────────────────────────────────────────────────
  Future<void> logout() async => await _auth.signOut();

  // ── Helpers ────────────────────────────────────────────────────
  String _authError(String code) {
    switch (code) {
      case 'user-not-found':       return 'Mtumiaji hajapatikana';
      case 'wrong-password':       return 'Nywila si sahihi';
      case 'email-already-in-use': return 'Barua pepe hii tayari inatumika';
      case 'weak-password':        return 'Nywila ni dhaifu sana';
      case 'invalid-email':        return 'Barua pepe si sahihi';
      case 'too-many-requests':   return 'Majaribio mengi. Jaribu baadaye';
      case 'user-disabled':        return 'Akaunti hii imefungwa';
      default:                     return 'Kosa la kiufundi: $code';
    }
  }
}