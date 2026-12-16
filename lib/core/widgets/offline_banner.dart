import 'package:flutter/material.dart';

import '../cache/connection_status.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// Bandeau visible seulement quand l'application est hors ligne.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ConnectionStatus.offline,
      builder: (context, isOffline, _) {
        if (!isOffline) return const SizedBox.shrink();
        return Container(
          width: double.infinity,
          color: AppColors.warning.withValues(alpha: 0.2),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Icon(Icons.cloud_off_outlined, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.tr('Hors ligne : dernières données enregistrées'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
