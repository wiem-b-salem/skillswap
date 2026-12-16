import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../core/models/user_model.dart';
import '../data/auth_failure.dart';
import '../data/auth_repository.dart';

enum AuthStatus { loading, unauthenticated, authenticated }

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<UserModel?>? _userSub;

  AuthStatus _status = AuthStatus.loading;
  UserModel? _user;
  bool _busy = false;
  AuthFailure? _failure;

  AuthProvider({AuthRepository? repository})
    : _repo = repository ?? AuthRepository() {
    _authSub = _repo.authStateChanges().listen(_onAuthChanged);
  }

  AuthStatus get status => _status;
  UserModel? get user => _user;
  bool get isBusy => _busy;
  AuthFailure? get failure => _failure;
  bool get isLoggedIn => _user != null;

  void _onAuthChanged(User? firebaseUser) {
    _userSub?.cancel();
    _userSub = null;

    if (firebaseUser == null) {
      _user = null;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    _status = AuthStatus.loading;
    notifyListeners();

    _userSub = _repo
        .watchUser(firebaseUser.uid)
        .listen(
          (profile) {
            _user = profile;
            if (profile != null) {
              _status = AuthStatus.authenticated;
              notifyListeners();
            }
          },
          onError: (_) {
            _failure = AuthFailure.unknown;
            _status = AuthStatus.unauthenticated;
            notifyListeners();
          },
        );
  }

  Future<bool> signIn(String email, String password) {
    return _run(() => _repo.signIn(email: email, password: password));
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) {
    return _run(
      () => _repo.register(
        name: name,
        email: email,
        password: password,
        role: role,
      ),
    );
  }

  Future<bool> signInWithGoogle() => _run(_repo.signInWithGoogle);

  Future<void> signOut() => _repo.signOut();

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _failure = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthException catch (e) {
      _failure = e.failure;
      return false;
    } catch (_) {
      _failure = AuthFailure.unknown;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }
}
