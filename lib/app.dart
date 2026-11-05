import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/bookings/screens/booking_loader_screen.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/auth_gate.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'features/splash/screens/splash_screen.dart';
import 'features/bookings/providers/booking_provider.dart';
import 'features/bookings/screens/payment_screen.dart';
import 'core/models/booking_model.dart';

class SkillSwapApp extends StatelessWidget {
  const SkillSwapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
      ],
      child: MaterialApp(
        title: 'SkillSwap',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const SplashScreen(),
        routes: {
          AppRoutes.onboarding: (_) => const OnboardingScreen(),
          AppRoutes.home: (_) => const AuthGate(),
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.booking: (context) => BookingLoaderScreen(offerId: ModalRoute.of(context)!.settings.arguments as String,),
          AppRoutes.payment: (context) => PaymentScreen(draft: ModalRoute.of(context)!.settings.arguments as BookingModel,),
        },
      ),
    );
  }
}
