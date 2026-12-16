import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_drawer.dart';
import 'app_router.dart';
import 'shell_keys.dart';
import 'tab_roots.dart';
import '../l10n/app_localizations.dart';
import '../widgets/offline_banner.dart';

import 'package:provider/provider.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/bookings/providers/booking_provider.dart';
import '../../features/notifications/services/booking_notifier.dart';
import '../../features/notifications/services/notification_service.dart';
import '../../features/settings/providers/settings_provider.dart';
import '../../features/ads/widgets/ad_banner.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  BookingNotifier? _bookingNotifier;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().user?.uid;
      NotificationService.instance.onAppReady(uid);
      if (uid == null) return;
      final settings = context.read<SettingsProvider>();
      _bookingNotifier = BookingNotifier(
        uid: uid,
        bookings: context.read<BookingProvider>(),
        l10n: () => AppLocalizations(settings.locale),
      )..start();
    });
  }

  @override
  void dispose() {
    _bookingNotifier?.stop();
    for (final controller in _heroControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  final List<GlobalKey<NavigatorState>> _navKeys = List.generate(
    4,
    (_) => GlobalKey<NavigatorState>(),
  );

  // Sans contrôleur, les animations Hero ne marchent pas dans un navigateur
  // imbriqué.
  final List<HeroController> _heroControllers = List.generate(
    4,
    (_) => MaterialApp.createMaterialHeroController(),
  );

  static final List<Widget Function()> _roots = [
    TabRoots.home,
    TabRoots.explore,
    TabRoots.sessions,
    TabRoots.profile,
  ];

  void _onTap(int i) {
    if (i == _index) {
      _navKeys[i].currentState?.popUntil((route) => route.isFirst);
    } else {
      setState(() => _index = i);
    }
  }

  void _onBack() {
    final scaffold = shellScaffoldKey.currentState;
    if (scaffold != null && scaffold.isDrawerOpen) {
      scaffold.closeDrawer();
      return;
    }
    final nav = _navKeys[_index].currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
    } else if (_index != 0) {
      setState(() => _index = 0);
    } else {
      SystemNavigator.pop();
    }
  }

  Route<dynamic> _routeFor(int tab, RouteSettings settings) {
    if (settings.name == Navigator.defaultRouteName) {
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => _roots[tab](),
      );
    }
    return AppRouter.onGenerateRoute(settings);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        key: shellScaffoldKey,
        drawer: const AppDrawer(),
        body: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: _index,
                children: List.generate(
                  4,
                  (i) => HeroControllerScope(
                    controller: _heroControllers[i],
                    child: Navigator(
                      key: _navKeys[i],
                      onGenerateRoute: (settings) => _routeFor(i, settings),
                    ),
                  ),
                ),
              ),
            ),
            const OfflineBanner(),
            if (_index == 0) const AdBanner(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _index,
          onTap: _onTap,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: theme.colorScheme.primary,
          unselectedItemColor: theme.colorScheme.onSurface.withValues(
            alpha: 0.55,
          ),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: context.tr('Accueil'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.search),
              activeIcon: const Icon(Icons.search),
              label: context.tr('Explorer'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.event_note_outlined),
              activeIcon: const Icon(Icons.event_note),
              label: context.tr('Mes séances'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person),
              label: context.tr('Profil'),
            ),
          ],
        ),
      ),
    );
  }
}
