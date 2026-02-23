import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:rufcc/features/settings/presentation/cubit/settings_state.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rufcc/core/routing/routes_helper.dart';
import 'package:rufcc/core/widgets/navigation_rail_rufcc.dart';
import 'package:rufcc/features/settings/service/systray_service.dart';
import 'package:rufcc/l10n/app_localizations.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key, required this.child});
  final Widget child;

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final _systrayService = AsusSystrayService();

  @override
  void initState() {
    super.initState();

    // Initialize systray service with translations
    // WidgetsBinding.instance.addPostFrameCallback ensures context is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final l10n = AppLocalizations.of(context);
      if (l10n != null) {
        _systrayService.init(l10n);
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, SettingsState>(
      listenWhen: (previous, current) => previous.language != current.language,
      listener: (context, state) {
        if (_systrayService.isTrayInitialized) {
          // Delay to ensure Flutter's locale is fully updated before grabbing l10n
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              final l10n = AppLocalizations.of(context);
              if (l10n != null) {
                _systrayService.updateL10n(l10n);
              }
            }
          });
        }
      },
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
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
