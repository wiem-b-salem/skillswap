import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import 'placeholder_screen.dart';

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => _page(settings),
    );
  }

  static Widget _page(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      // ---------- Eya ----------
      case AppRoutes.tutorProfile:
        return PlaceholderScreen(
          title: 'Profil du tuteur',
          info: "Écran d'Eya. Argument tutorId : $args",
        );
      case AppRoutes.offerDetail:
        return PlaceholderScreen(
          title: "Détail d'une offre",
          info: "Écran d'Eya. Argument offerId : $args",
        );
      case AppRoutes.createOffer:
        return const PlaceholderScreen(
          title: 'Créer une offre',
          info: "Écran d'Eya.",
        );
      case AppRoutes.myOffers:
        return const PlaceholderScreen(
          title: 'Mes offres',
          info: "Écran d'Eya.",
        );
      case AppRoutes.review:
        return PlaceholderScreen(
          title: 'Avis',
          info: "Écran d'Eya. Argument bookingId : $args",
        );

      // ---------- Wiem ----------
      case AppRoutes.booking:
        return PlaceholderScreen(
          title: 'Réservation',
          info: 'Écran de Wiem. Argument offerId : $args',
        );
      case AppRoutes.payment:
        return PlaceholderScreen(
          title: 'Paiement',
          info: 'Écran de Wiem. Argument : $args',
        );
      case AppRoutes.confirmation:
        return PlaceholderScreen(
          title: 'Confirmation',
          info: 'Écran de Wiem. Argument bookingId : $args',
        );
      case AppRoutes.sessionDetail:
        return PlaceholderScreen(
          title: 'Détail séance',
          info: 'Écran de Wiem. Argument bookingId : $args',
        );
      case AppRoutes.wallet:
        return const PlaceholderScreen(
          title: 'Portefeuille',
          info: 'Écran de Wiem.',
        );

      // ---------- Mariem ----------
      case AppRoutes.quiz:
        return const PlaceholderScreen(
          title: 'Quiz du jour',
          info: 'Écran de Mariem (tâche 9).',
        );
      case AppRoutes.settings:
        return const PlaceholderScreen(
          title: 'Paramètres',
          info: 'Écran de Mariem (tâche 7).',
        );
      case AppRoutes.profileEdit:
        return const PlaceholderScreen(
          title: 'Modifier le profil',
          info: 'Écran de Mariem (tâche 7).',
        );
      case AppRoutes.about:
        return const PlaceholderScreen(
          title: 'À propos',
          info: 'Écran de Mariem (tâche 7).',
        );
      case AppRoutes.aiAssistant:
        return const PlaceholderScreen(
          title: 'Assistant IA',
          info: 'Écran de Mariem (tâche 10).',
        );

      default:
        return PlaceholderScreen(
          title: 'Page introuvable',
          info: 'Route : ${settings.name}',
        );
    }
  }
}
