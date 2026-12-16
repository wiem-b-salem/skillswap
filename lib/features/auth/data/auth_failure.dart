enum AuthFailure {
  invalidCredentials,
  emailInUse,
  weakPassword,
  invalidEmail,
  network,
  cancelled,
  unknown,
}

class AuthException implements Exception {
  final AuthFailure failure;

  const AuthException(this.failure);
}
