import 'dart:async';

import 'package:flutter/foundation.dart';

/// Indique si les données affichées viennent du téléphone et non du serveur.
abstract final class ConnectionStatus {
  static final ValueNotifier<bool> offline = ValueNotifier(false);

  static Timer? _timer;

  static void report({required bool fromCache}) {
    if (!fromCache) {
      _timer?.cancel();
      _timer = null;
      offline.value = false;
      return;
    }
    // Firestore répond souvent depuis son cache juste avant le serveur :
    // on attend un peu pour ne pas afficher le bandeau pour rien.
    _timer ??= Timer(const Duration(seconds: 3), () => offline.value = true);
  }
}
