import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/model_constants.dart';
import '../../../core/models/transaction_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/wallet_provider.dart';
import '../widgets/top_up_sheet.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  late Stream<List<TransactionModel>> _transactions;

  @override
  void initState() {
    super.initState();
    _transactions = _load();
  }

  Stream<List<TransactionModel>> _load() {
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return Stream.value(const []);
    return context.read<WalletProvider>().watchTransactions(uid);
  }

  Future<void> _topUp() async {
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => TopUpSheet(uid: uid),
    );
    if (ok == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr(
            ok ? 'Crédits ajoutés' : 'Une erreur est survenue. Réessaie.',
          ),
        ),
        backgroundColor: ok ? null : Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final credits = context.watch<AuthProvider>().user?.credits ?? 0;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Portefeuille'))),
      body: StreamBuilder<List<TransactionModel>>(
        stream: _transactions,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('ERREUR PORTEFEUILLE : ${snapshot.error}');
            return ErrorView(
              message: context.tr("Impossible de charger l'historique."),
              retryLabel: context.tr('Réessayer'),
              onRetry: () => setState(() => _transactions = _load()),
            );
          }
          final transactions = snapshot.data;
          if (transactions == null) return const LoadingIndicator();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _balanceCard(credits),
              const SizedBox(height: 24),
              Text(
                context.tr('Historique'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              if (transactions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    context.tr('Aucun mouvement pour le moment.'),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                for (final transaction in transactions) _tile(transaction),
            ],
          );
        },
      ),
    );
  }

  Widget _balanceCard(int credits) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Mon solde'),
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('{n} crédits', {'n': '$credits'}),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
              ),
              onPressed: _topUp,
              icon: const Icon(Icons.add),
              label: Text(context.tr('Recharger')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(TransactionModel transaction) {
    final (icon, title) = switch (transaction.type) {
      TransactionType.welcome => (Icons.card_giftcard, 'Bienvenue'),
      TransactionType.topup => (Icons.add_card, 'Recharge'),
      TransactionType.spend => (Icons.event_available, 'Séance réservée'),
      TransactionType.refund => (Icons.undo, 'Remboursement'),
      TransactionType.earn => (Icons.school_outlined, 'Séance donnée'),
      _ => (Icons.swap_horiz, 'Mouvement'),
    };
    final isGain = transaction.amount >= 0;
    final color = isGain ? AppColors.success : AppColors.error;
    final day = formatDay(context, transaction.createdAt);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.14),
        child: Icon(icon, color: color),
      ),
      title: Text(context.tr(title)),
      subtitle: Text(
        // Le titre de l'offre n'est utile que pour les séances.
        transaction.bookingId == null ? day : '${transaction.label} · $day',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        '${isGain ? '+' : ''}${transaction.amount}',
        textDirection: TextDirection.ltr,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
