import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rufcc/core/routing/routes_helper.dart';
import 'package:rufcc/core/widgets/navigation_rail_rufcc.dart';
import 'package:rufcc/core/services/systray_service.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'dart:async';

// Use getFullPossibleRoutes for the router, but we'll use a dynamic list for the UI
final allPossibleRoutes = getFullPossibleRoutes();

class MainLayout extends StatefulWidget {
  const MainLayout({super.key, required this.child});
  final Widget child;

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> with TrayListener {
  bool _isTrayInitialized = false;
  StreamSubscription? _appSettingsSub;
  StreamSubscription? _systrayStateSub;

  @override
  void initState() {
    super.initState();
    trayManager.addListener(this);

    // Sync localized menu items
    _appSettingsSub = AppSettingsSignal.rustSignalStream.listen((signal) {
      if (_isTrayInitialized) {
        // Delay to ensure L10n is updated
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            final l10n = AppLocalizations.of(context);
            if (l10n != null) {
              _updateTrayMenu(l10n);
            }
          }
        });
      }
    });

    // Listen for systray state changes
    _systrayStateSub = SystrayStateSignal.rustSignalStream.listen((signal) {
      final state = signal.message;
      setSystrayActive(state.isSupported && state.isEnabled);
      _handleTrayStateChange(state.isSupported && state.isEnabled);
    });

    // Initial state request based on user preference
    getSystrayEnabled().then((enabled) {
      setSystrayEnabled(enabled);
    });
  }

  @override
  void dispose() {
    trayManager.removeListener(this);
    _appSettingsSub?.cancel();
    _systrayStateSub?.cancel();
    super.dispose();
  }

  Future<void> _handleTrayStateChange(bool shouldShow) async {
    if (shouldShow && !_isTrayInitialized) {
      await _createTray();
    } else if (!shouldShow && _isTrayInitialized) {
      await trayManager.destroy();
      _isTrayInitialized = false;
    }
  }

  Future<void> _createTray() async {
    if (_isTrayInitialized) return;

    try {
      const String iconPath = 'assets/images/tray_icon.png';
      await trayManager.setIcon(iconPath);
      _isTrayInitialized = true;

      if (mounted) {
        final l10n = AppLocalizations.of(context);
        if (l10n != null) {
          _updateTrayMenu(l10n);
        }
      }
    } catch (e) {
      debugPrint('Error creating tray: $e');
    }
  }

  Future<void> _updateTrayMenu(AppLocalizations l10n) async {
    if (!_isTrayInitialized) return;

    final List<MenuItem> items = [
      MenuItem(key: 'show_window', label: l10n.tray_show),
      MenuItem.separator(),
      MenuItem(key: 'exit_app', label: l10n.tray_exit),
    ];
    await trayManager.setContextMenu(Menu(items: items));
  }

  @override
  void onTrayIconMouseDown() {
    showWindow();
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    if (menuItem.key == 'show_window') {
      showWindow();
    } else if (menuItem.key == 'exit_app') {
      trayManager.destroy().then((_) => exit(0));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final currentRoutes = getAllRoutes();
    final index = _calculateSelectedIndex(context, currentRoutes);
    final sizeApp = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        titleTextStyle: textTheme.headlineMedium,
        backgroundColor: colorScheme.surfaceContainer,
        title: Text(getIntlNameRoute(currentRoutes[index], context)),
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          NavigationRailRufcc(
            expanded: sizeApp.width > 900,
            routes: currentRoutes,
            selectedIndex: index,
            onDestinationSelected: (int selectedIndex) {
              context.go(currentRoutes[selectedIndex].path);
            },
            onExit: () => exit(0),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: widget.child,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

int _calculateSelectedIndex(BuildContext context, List<MyRoutes> routes) {
  if (routes.isEmpty) return 0;

  final String location = GoRouterState.of(context).uri.path;
  for (int i = 0; i < routes.length; i++) {
    if (location == routes[i].path) return i;
  }
  return 0;
}
