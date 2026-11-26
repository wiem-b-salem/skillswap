import 'package:flutter/material.dart';

import '../widgets/widgets.dart';
import 'app_menu_button.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;
  final String? info;
  final bool showMenu;
  final String? testRoute;

  const PlaceholderScreen({
    super.key,
    required this.title,
    this.info,
    this.showMenu = false,
    this.testRoute,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: showMenu ? const AppMenuButton() : null,
      ),
      body: Column(
        children: [
          Expanded(
            child: EmptyState(
              icon: Icons.construction_outlined,
              title: 'Écran en construction',
              message: info,
            ),
          ),
          if (testRoute != null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: AppButton(
                label: 'Tester la navigation interne',
                outlined: true,
                onPressed: () =>
                    Navigator.of(context)
                        .pushNamed(testRoute!, arguments: 'test'),
              ),
            ),
        ],
      ),
    );
  }
}
