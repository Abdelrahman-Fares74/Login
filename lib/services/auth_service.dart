import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Thrown with a Firebase Auth error code; UI maps it to Arabic/English.
class AuthFailure implements Exception {
  final String code;
  const AuthFailure(this.code);
  @override
  String toString() => 'AuthFailure($code)';
}

class AuthService {
  AuthService({required this.firebaseReady});

  /// False until Mohamed runs `flutterfire configure`. Auth actions then
  /// fail honestly with 'firebase-not-configured' instead of faking success.
  final bool firebaseReady;

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  void _ensureReady() {
    if (!firebaseReady) throw const AuthFailure('firebase-not-configured');
  }

  User? get currentUser => firebaseReady ? _auth.currentUser : null;

  Stream<User?> authStateChanges() =>
      firebaseReady ? _auth.authStateChanges() : Stream.value(null);

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _ensureReady();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;
      await user.updateDisplayName(name.trim());
      await user.sendEmailVerification();
      await _db.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'emailVerified': false,
        // Password is NEVER stored anywhere.
      });
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.code);
    }
  }

  Future<User> login({required String email, required String password}) async {
    _ensureReady();
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return cred.user!;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.code);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    _ensureReady();
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.code);
    }
  }

  Future<void> resendVerification() async {
    _ensureReady();
    try {
      await _auth.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.code);
    }
  }

  /// Reloads the user from Firebase; returns true when now verified.
  /// Also mirrors the verified flag into users/{uid}.
  Future<bool> refreshVerified() async {
    _ensureReady();
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    final fresh = _auth.currentUser;
    final verified = fresh?.emailVerified ?? false;
    if (verified && fresh != null) {
      await _db
          .collection('users')
          .doc(fresh.uid)
          .set({'emailVerified': true}, SetOptions(merge: true));
    }
    return verified;
  }

  Future<void> signOut() async {
    if (firebaseReady) await _auth.signOut();
  }
}
