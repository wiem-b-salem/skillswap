import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/widgets.dart';
import '../providers/wallet_provider.dart';

/// Choix d'un pack de crédits ; renvoie true ou false après le paiement.
class TopUpSheet extends StatefulWidget {
  final String uid;

  const TopUpSheet({super.key, required this.uid});

  @override
  State<TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends State<TopUpSheet> {
  /// Crédits : prix en dinars.
  static const _packs = {10: 5, 20: 9, 50: 20};

  int _credits = 10;

  Future<void> _pay() async {
    final ok = await context.read<WalletProvider>().simulateTopUp(
      widget.uid,
      _credits,
    );
    if (!mounted) return;
    Navigator.of(context).pop(ok);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLoading = context.watch<WalletProvider>().isLoading;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('Recharger mes crédits'),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            for (final pack in _packs.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _packTile(pack.key, pack.value, isLoading),
              ),
            const SizedBox(height: 6),
            Text(
              context.tr("Paiement simulé : aucun argent réel n'est débité."),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            AppButton(
              label: context.tr('Payer {n} DT', {'n': '${_packs[_credits]}'}),
              isLoading: isLoading,
              onPressed: _pay,
            ),
          ],
        ),
      ),
    );
  }

  Widget _packTile(int credits, int price, bool isLoading) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = credits == _credits;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: isLoading ? null : () => setState(() => _credits = credits),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? scheme.primary.withValues(alpha: 0.12) : null,
          border: Border.all(
            color: selected ? scheme.primary : theme.dividerColor,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(Icons.toll_outlined, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.tr('{n} crédits', {'n': '$credits'}),
                style: theme.textTheme.titleSmall,
              ),
            ),
            Text('$price DT'),
          ],
        ),
      ),
    );
  }
}
