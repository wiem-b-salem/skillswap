import 'package:flutter/material.dart';

import 'app_button.dart';

class ErrorView extends StatelessWidget {
  final String message;
  final String? retryLabel;
  final VoidCallback? onRetry;

  const ErrorView({
    super.key,
    required this.message,
    this.retryLabel,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (retryLabel != null && onRetry != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: 220,
                child: AppButton(
                  label: retryLabel!,
                  onPressed: onRetry,
                  outlined: true,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}