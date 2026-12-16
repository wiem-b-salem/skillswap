import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/navigation/main_shell.dart';
import '../../../core/widgets/widgets.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthProvider, AuthStatus>((a) => a.status);

    switch (status) {
      case AuthStatus.loading:
        return const Scaffold(body: LoadingIndicator());
      case AuthStatus.unauthenticated:
        return const LoginScreen();
      case AuthStatus.authenticated:
        return const MainShell();
    }
  }
}
