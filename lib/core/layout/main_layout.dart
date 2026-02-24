import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:rufcc/features/settings/presentation/cubit/settings_state.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rufcc/core/routing/routes_helper.dart';
import 'package:rufcc/core/widgets/navigation_rail_rufcc.dart';
import 'package:rufcc/features/settings/service/systray_service.dart';
import 'package:rufcc/core/routing/cubit/navigation_cubit.dart';
import 'package:rufcc/core/routing/cubit/navigation_state.dart';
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
    final sizeApp = MediaQuery.of(context).size;

    return BlocBuilder<NavigationCubit, NavigationState>(
      builder: (context, navState) {
        final currentRoutes = navState.currentRoutes;
        final index = _syncSelectedIndex(context, currentRoutes);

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
                baseRoutes: navState.baseRoutes,
                oemRoutes: navState.oemRoutes,
                finalRoutes: navState.finalRoutes,
                selectedIndex: index,
                onDestinationSelected: (int selectedIndex) {
                  context.read<NavigationCubit>().navigateTo(selectedIndex);
                },
                onExit: () => exit(0),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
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
      },
    );
  }
}

int _syncSelectedIndex(BuildContext context, List<MyRoutes> routes) {
  if (routes.isEmpty) return 0;

  final String location = GoRouterState.of(context).uri.path;
  final index = routes.indexWhere((route) => route.path == location);

  return index != -1 ? index : 0;
}
