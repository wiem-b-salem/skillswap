import 'package:flutter/material.dart';

import '../../features/profile/screens/profile_screen.dart';
import '../routes/app_routes.dart';
import 'placeholder_screen.dart';

abstract final class TabRoots {
  // Eya : remplace cet écran provisoire par ton écran Accueil.
  static Widget home() => const PlaceholderScreen(
    title: 'Accueil',
    info: "Écran d'Eya (Accueil).",
    showMenu: true,
    testRoute: AppRoutes.offerDetail,
  );

  // Eya : remplace cet écran provisoire par ton écran Explorer.
  static Widget explore() => const PlaceholderScreen(
    title: 'Explorer',
    info: "Écran d'Eya (Explorer).",
    showMenu: true,
  );

  // Wiem : remplace cet écran provisoire par ton écran Mes séances.
  static Widget sessions() => const PlaceholderScreen(
    title: 'Mes séances',
    info: 'Écran de Wiem (Mes séances).',
    showMenu: true,
  );

  // Mariem : version simple, elle sera complétée à la tâche 7.
  static Widget profile() => const ProfileScreen();
}
