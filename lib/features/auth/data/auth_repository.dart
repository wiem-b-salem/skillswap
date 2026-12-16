import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/models/model_constants.dart';
import '../../../core/models/transaction_model.dart';
import '../../../core/models/user_model.dart';
import 'auth_failure.dart';
import 'google_config.dart';

class AuthRepository {
  static const int welcomeCredits = 10;
  static bool _googleReady = false;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? db})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = db ?? FirebaseFirestore.instance;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Stream<UserModel?> watchUser(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      final data = doc.data();
      if (!doc.exists || data == null) return null;
      return UserModel.fromMap(data, doc.id);
    });
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;
      await user.updateDisplayName(name.trim());
      await _createUserDocument(
        user: user,
        displayName: name.trim(),
        role: role,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapCode(e.code));
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _ensureUserDocument(cred.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapCode(e.code));
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      if (!_googleReady) {
        await GoogleSignIn.instance.initialize(
          serverClientId: kGoogleServerClientId.isEmpty
              ? null
              : kGoogleServerClientId,
        );
        _googleReady = true;
      }
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthException(AuthFailure.unknown);
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final cred = await _auth.signInWithCredential(credential);
      await _ensureUserDocument(cred.user!);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthException(AuthFailure.cancelled);
      }
      throw const AuthException(AuthFailure.unknown);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapCode(e.code));
    }
  }

  Future<void> signOut() async {
    if (_googleReady) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    await _auth.signOut();
  }

  Future<void> _createUserDocument({
    required User user,
    required String displayName,
    String role = UserRole.both,
  }) async {
    final now = DateTime.now();
    final model = UserModel(
      uid: user.uid,
      displayName: displayName,
      email: user.email ?? '',
      photoUrl: user.photoURL ?? '',
      role: role,
      credits: welcomeCredits,
      createdAt: now,
    );
    final welcome = TransactionModel(
      id: '',
      userId: user.uid,
      type: TransactionType.welcome,
      amount: welcomeCredits,
      label: 'Crédits de bienvenue',
      createdAt: now,
    );

    final batch = _db.batch();
    batch.set(_db.collection('users').doc(user.uid), model.toMap());
    batch.set(_db.collection('transactions').doc(), welcome.toMap());
    await batch.commit();
  }

  Future<void> _ensureUserDocument(User user) async {
    final snap = await _db.collection('users').doc(user.uid).get();
    if (snap.exists) return;
    final fallbackName = user.email?.split('@').first ?? '';
    await _createUserDocument(
      user: user,
      displayName: (user.displayName?.isNotEmpty ?? false)
          ? user.displayName!
          : fallbackName,
    );
  }

  AuthFailure _mapCode(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return AuthFailure.invalidCredentials;
      case 'email-already-in-use':
        return AuthFailure.emailInUse;
      case 'weak-password':
        return AuthFailure.weakPassword;
      case 'invalid-email':
        return AuthFailure.invalidEmail;
      case 'network-request-failed':
        return AuthFailure.network;
      default:
        return AuthFailure.unknown;
    }
  }
}
