import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../../core/error/exceptions.dart';
import '../models/auth_user_model.dart';

abstract interface class AuthRemoteDataSource {
  Stream<AuthUserModel?> get authStateChanges;
  Future<AuthUserModel> signInWithEmail({required String email, required String password});
  Future<AuthUserModel> signUpWithEmail({required String email, required String password});
  Future<AuthUserModel> signInWithGoogle();
  Future<AuthUserModel> signInWithApple();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
    required FirebaseFirestore firestore,
  })  : _auth = firebaseAuth,
        _googleSignIn = googleSignIn,
        _firestore = firestore;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final FirebaseFirestore _firestore;

  /// Creates the users/{uid} document on first successful sign-in
  Future<void> _createProfileIfNeeded(User user) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final snap = await docRef.get();
    if (!snap.exists) {
      await docRef.set({
        'email': user.email,
        'created_at': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Stream<AuthUserModel?> get authStateChanges =>
      _auth.authStateChanges().map(
        (user) => user == null ? null : AuthUserModel.fromFirebase(user),
      );

  @override
  Future<AuthUserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _createProfileIfNeeded(result.user!);
      return AuthUserModel.fromFirebase(result.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    }
  }

  @override
  Future<AuthUserModel> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _createProfileIfNeeded(result.user!);
      return AuthUserModel.fromFirebase(result.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    }
  }

  @override
  Future<AuthUserModel> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw const AuthException('Google sign-in was cancelled.');
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final result = await _auth.signInWithCredential(credential);
      await _createProfileIfNeeded(result.user!);
      return AuthUserModel.fromFirebase(result.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    }
  }

  @override
  Future<AuthUserModel> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );
      final result = await _auth.signInWithCredential(oauthCredential);
      await _createProfileIfNeeded(result.user!);
      return AuthUserModel.fromFirebase(result.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    }
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  /// Maps Firebase error codes to human-readable Arabic/English strings.
  /// NEVER surface raw Firebase error codes to the UI.
  String _mapFirebaseCode(String code) => switch (code) {
        'user-not-found' => 'No account found for this email.',
        'wrong-password' => 'Incorrect password. Please try again.',
        'email-already-in-use' => 'An account already exists with this email.',
        'weak-password' => 'Password must be at least 8 characters.',
        'invalid-email' => 'Please enter a valid email address.',
        'network-request-failed' => 'No internet connection. Please try again.',
        'too-many-requests' => 'Too many attempts. Please wait a moment.',
        'user-disabled' => 'This account has been disabled.',
        'account-exists-with-different-credential' =>
          'This email is linked to a different sign-in method.',
        'operation-not-allowed' => 'This sign-in method is not enabled.',
        _ => 'Something went wrong. Please try again.',
      };
}
