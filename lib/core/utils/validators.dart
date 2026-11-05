abstract final class Validators {
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Champ obligatoire';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Champ obligatoire';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(value.trim())) return 'Email invalide';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Champ obligatoire';
    if (value.length < 6) return '6 caractères minimum';
    return null;
  }

  static String? confirm(String? value, String original) {
    if (value == null || value.isEmpty) return 'Champ obligatoire';
    if (value != original) return 'Les mots de passe ne correspondent pas';
    return null;
  }
}
