import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/routes/app_routes.dart';
import '../providers/settings_provider.dart';
import '../../../core/widgets/widgets.dart';
import '../../notifications/services/notification_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Paramètres'))),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(context.tr('Langue'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'fr', label: Text('Français')),
              ButtonSegment(value: 'en', label: Text('English')),
              ButtonSegment(value: 'ar', label: Text('العربية')),
            ],
            selected: {settings.locale.languageCode},
            onSelectionChanged: (s) => settings.setLanguage(s.first),
          ),
          const SizedBox(height: 28),
          Text(context.tr('Thème'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(context.tr('Système')),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(context.tr('Clair')),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text(context.tr('Sombre')),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => settings.setThemeMode(s.first),
          ),
          const SizedBox(height: 28),
          Text(context.tr('Compte'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline),
            title: Text(context.tr('Modifier le profil')),
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.profileEdit),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline),
            title: Text(context.tr('À propos')),
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
          ),
          const SizedBox(height: 28),
          Text(context.tr('Notifications'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          AppButton(
            label: context.tr('Notification immédiate'),
            outlined: true,
            icon: Icons.notifications_active_outlined,
            onPressed: () => NotificationService.instance.show(
              id: 1,
              title: context.tr('Test SkillSwap'),
              body: context.tr('Ceci est une notification de test.'),
              route: AppRoutes.sessionDetail,
              argument: 'test',
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: context.tr('Notification dans 10 secondes'),
            outlined: true,
            icon: Icons.schedule,
            onPressed: () async {
              final title = context.tr('Test SkillSwap');
              final body = context.tr('Notification programmée reçue.');
              final hint = context.tr(
                "Mets l'application en arrière-plan : la notification arrive dans 10 secondes.",
              );
              final messenger = ScaffoldMessenger.of(context);
              await NotificationService.instance.schedule(
                id: 2,
                title: title,
                body: body,
                when: DateTime.now().add(const Duration(seconds: 10)),
                route: AppRoutes.sessionDetail,
                argument: 'test',
              );
              messenger.showSnackBar(SnackBar(content: Text(hint)));
            },
          ),
        ],
      ),
    );
  }
}
