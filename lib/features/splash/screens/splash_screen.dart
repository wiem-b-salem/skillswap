import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../../core/routes/app_routes.dart';
import '../../onboarding/data/onboarding_storage.dart';
import '../../../core/l10n/app_localizations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final doneFuture = OnboardingStorage.isDone();
    await Future.delayed(const Duration(milliseconds: 2400));
    final done = await doneFuture;
    if (!mounted) return;
    Navigator.of(context)
        .pushReplacementNamed(done ? AppRoutes.home : AppRoutes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(
              'assets/lottie/splash.json',
              width: 200,
              height: 200,
              repeat: false,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.swap_horiz_rounded,
                size: 96,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'SkillSwap',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.tr('Apprends · Partage · Gagne'),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
