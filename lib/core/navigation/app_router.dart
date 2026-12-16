import 'package:flutter/material.dart';

import '../../features/ai_assistant/screens/ai_assistant_screen.dart';
import '../../features/bookings/screens/booking_loader_screen.dart';
import '../../features/bookings/screens/confirmation_screen.dart';
import '../../features/bookings/screens/payment_screen.dart';
import '../../features/bookings/screens/session_detail_screen.dart';
import '../../features/offers/screens/create_offer_screen.dart';
import '../../features/offers/screens/my_offers_screen.dart';
import '../../features/offers/screens/offer_detail_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/quiz/screens/quiz_screen.dart';
import '../../features/reviews/screens/review_screen.dart';
import '../../features/reviews/screens/tutor_profile_screen.dart';
import '../../features/settings/screens/about_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/wallet/screens/wallet_screen.dart';
import '../models/booking_model.dart';
import '../models/offer_model.dart';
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
      // ---------- Offres et avis ----------
      case AppRoutes.tutorProfile:
        return TutorProfileScreen(tutorId: args as String);
      case AppRoutes.offerDetail:
        return OfferDetailScreen(offerId: args as String);
      case AppRoutes.createOffer:
        return CreateOfferScreen(offer: args as OfferModel?);
      case AppRoutes.myOffers:
        return const MyOffersScreen();
      case AppRoutes.review:
        return ReviewScreen(bookingId: args as String);

      // ---------- Réservations et crédits ----------
      case AppRoutes.booking:
        return BookingLoaderScreen(offerId: args as String);
      case AppRoutes.payment:
        return PaymentScreen(draft: args as BookingModel);
      case AppRoutes.confirmation:
        return ConfirmationScreen(bookingId: args as String);
      case AppRoutes.sessionDetail:
        return SessionDetailScreen(bookingId: args as String);
      case AppRoutes.wallet:
        return const WalletScreen();

      // ---------- Mariem ----------
      case AppRoutes.quiz:
        return const QuizScreen();
      case AppRoutes.settings:
        return const SettingsScreen();
      case AppRoutes.profileEdit:
        return const EditProfileScreen();
      case AppRoutes.about:
        return const AboutScreen();
      case AppRoutes.aiAssistant:
        return const AiAssistantScreen();

      default:
        return PlaceholderScreen(
          title: 'Page introuvable',
          info: 'Route : ${settings.name}',
        );
    }
  }
}
