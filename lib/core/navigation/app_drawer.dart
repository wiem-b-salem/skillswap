import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../routes/app_routes.dart';
import '../l10n/app_localizations.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _open(BuildContext context, String route) {
    Navigator.of(context).pop();
    Navigator.of(context, rootNavigator: true).pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final theme = Theme.of(context);
    final name = user?.displayName ?? '';
    final initial = name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: theme.colorScheme.primary,
                    child: Text(
                      initial,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          user?.email ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.tr('{n} crédits', {
                            'n': '${user?.credits ?? 0}',
                          }),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet_outlined),
              title: Text(context.tr('Portefeuille')),
              onTap: () => _open(context, AppRoutes.wallet),
            ),
            ListTile(
              leading: const Icon(Icons.quiz_outlined),
              title: Text(context.tr('Quiz du jour')),
              onTap: () => _open(context, AppRoutes.quiz),
            ),
            ListTile(
              leading: const Icon(Icons.local_offer_outlined),
              title: Text(context.tr('Mes offres')),
              onTap: () => _open(context, AppRoutes.myOffers),
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome_outlined),
              title: Text(context.tr('Assistant IA')),
              onTap: () => _open(context, AppRoutes.aiAssistant),
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: Text(context.tr('Paramètres')),
              onTap: () => _open(context, AppRoutes.settings),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(context.tr('À propos')),
              onTap: () => _open(context, AppRoutes.about),
            ),
            const Spacer(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(context.tr('Se déconnecter')),
              onTap: () {
                Navigator.of(context).pop();
                auth.signOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}
