import 'auth_failure.dart';

String authFailureText(AuthFailure failure) {
  switch (failure) {
    case AuthFailure.invalidCredentials:
      return 'Email ou mot de passe incorrect.';
    case AuthFailure.emailInUse:
      return 'Cette adresse email est déjà utilisée.';
    case AuthFailure.weakPassword:
      return 'Mot de passe trop faible (6 caractères minimum).';
    case AuthFailure.invalidEmail:
      return "L'adresse email n'est pas valide.";
    case AuthFailure.network:
      return 'Problème de connexion internet. Réessaie.';
    case AuthFailure.cancelled:
      return 'Connexion annulée.';
    case AuthFailure.unknown:
      return 'Une erreur est survenue. Réessaie.';
  }
}
