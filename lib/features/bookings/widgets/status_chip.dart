import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/model_constants.dart';
import '../../../core/theme/app_colors.dart';

class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  static const _labels = {
    BookingStatus.pending: 'En attente',
    BookingStatus.accepted: 'Acceptée',
    BookingStatus.refused: 'Refusée',
    BookingStatus.cancelled: 'Annulée',
    BookingStatus.completed: 'Terminée',
  };

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      BookingStatus.pending => AppColors.warning,
      BookingStatus.accepted => AppColors.success,
      BookingStatus.refused => AppColors.error,
      BookingStatus.completed => AppColors.primary,
      _ => Colors.grey,
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 6),
          Text(
            context.tr(_labels[status] ?? status),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
