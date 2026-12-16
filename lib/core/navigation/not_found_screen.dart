import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../widgets/widgets.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: EmptyState(
        icon: Icons.search_off,
        title: context.tr('Page introuvable'),
      ),
    );
  }
}
