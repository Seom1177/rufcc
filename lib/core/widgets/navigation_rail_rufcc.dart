import 'package:flutter/material.dart';
import 'package:rufcc/core/routing/routes_helper.dart';
import 'package:rufcc/vendor/utils/asset_utils.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

class NavigationRailRufcc extends StatelessWidget {
  const NavigationRailRufcc({
    super.key,
    required this.expanded,
    required this.routes,
    required this.baseRoutes,
    this.oemRoutes,
    required this.finalRoutes,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onExit,
  });

  final bool expanded;
  final List<MyRoutes> routes;
  final List<MyRoutes> baseRoutes;
  final List<MyRoutes>? oemRoutes;
  final List<MyRoutes> finalRoutes;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onExit;

  static const double _minWidthForText = 120.0;
  static const Duration _animationDuration = Duration(milliseconds: 800);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final oemRoutesList = oemRoutes;
    final hasOemRoutes = oemRoutesList != null && oemRoutesList.isNotEmpty;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 10, left: 10),
      child: AnimatedContainer(
        duration: _animationDuration,
        curve: Curves.easeOutCirc,
        width: expanded ? 200 : 75,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final shouldShowText = constraints.maxWidth >= _minWidthForText;

            return ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ColoredBox(
                color: colorScheme.surfaceContainerLow,
                child: Column(
                  children: [
                    _Banner(shouldShowText: shouldShowText),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            _SectionHeader(
                              title: l10n.general,
                              shouldShowText: shouldShowText,
                            ),
                            for (final route in baseRoutes)
                              _NavItem(
                                key: ValueKey(route.path),
                                route: route,
                                isSelected:
                                    routes.indexOf(route) == selectedIndex,
                                shouldShowText: shouldShowText,
                                onTap: () => onDestinationSelected(
                                  routes.indexOf(route),
                                ),
                              ),
                            if (hasOemRoutes) ...[
                              const _NavDivider(),
                              _SectionHeader(
                                title: l10n.asus_features,
                                shouldShowText: shouldShowText,
                              ),
                              for (final route in oemRoutesList)
                                if (route.isEnabled)
                                  _NavItem(
                                    key: ValueKey(route.path),
                                    route: route,
                                    isSelected:
                                        routes.indexOf(route) == selectedIndex,
                                    shouldShowText: shouldShowText,
                                    onTap: () => onDestinationSelected(
                                      routes.indexOf(route),
                                    ),
                                  ),
                            ],
                            const _NavDivider(),
                            _SectionHeader(
                              title: l10n.app_related,
                              shouldShowText: shouldShowText,
                            ),
                            for (final route in finalRoutes)
                              _NavItem(
                                key: ValueKey(route.path),
                                route: route,
                                isSelected:
                                    routes.indexOf(route) == selectedIndex,
                                shouldShowText: shouldShowText,
                                onTap: () => onDestinationSelected(
                                  routes.indexOf(route),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    _ExitButton(shouldShowText: shouldShowText, onExit: onExit),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.shouldShowText});

  final bool shouldShowText;

  @override
  Widget build(BuildContext context) {
    final vendor = rust.SystemInfoSignal.latestRustSignal?.message.vendor;
    final banner = getVendorImageRoute(vendor);
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final double logicalHeight = shouldShowText ? 120 : 75;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCirc,
      height: logicalHeight,
      width: double.infinity,
      margin: const EdgeInsets.all(8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          banner,
          fit: BoxFit.contain,
          cacheHeight: (logicalHeight * dpr).round(),
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.shouldShowText});

  final String title;
  final bool shouldShowText;

  @override
  Widget build(BuildContext context) {
    if (!shouldShowText) return const SizedBox.shrink();
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _NavDivider extends StatelessWidget {
  const _NavDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Divider(
        color: Theme.of(context).colorScheme.outlineVariant,
        thickness: 1,
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    super.key,
    required this.route,
    required this.isSelected,
    required this.shouldShowText,
    required this.onTap,
  });

  final MyRoutes route;
  final bool isSelected;
  final bool shouldShowText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.secondaryContainer
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: shouldShowText
              ? _ExpandedItemContent(route: route, isSelected: isSelected)
              : _CollapsedItemContent(route: route, isSelected: isSelected),
        ),
      ),
    );
  }
}

class _ExpandedItemContent extends StatelessWidget {
  const _ExpandedItemContent({required this.route, required this.isSelected});

  final MyRoutes route;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final color = isSelected
        ? colorScheme.onSecondaryContainer
        : colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          IconTheme.merge(
            data: IconThemeData(color: color, size: 24),
            child: route.icon,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              getIntlNameRoute(route: route, localizations: l10n),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CollapsedItemContent extends StatelessWidget {
  const _CollapsedItemContent({required this.route, required this.isSelected});

  final MyRoutes route;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = isSelected
        ? colorScheme.onSecondaryContainer
        : colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: IconTheme.merge(
        data: IconThemeData(color: color, size: 24),
        child: route.icon,
      ),
    );
  }
}

class _ExitButton extends StatelessWidget {
  const _ExitButton({required this.shouldShowText, required this.onExit});

  final bool shouldShowText;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: SizedBox(
        width: double.infinity,
        height: 40,
        child: TextButton(
          onPressed: onExit,
          style: TextButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: shouldShowText
              ? const _ExitButtonExpanded()
              : const Icon(Icons.logout),
        ),
      ),
    );
  }
}

class _ExitButtonExpanded extends StatelessWidget {
  const _ExitButtonExpanded();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.logout),
        const SizedBox(width: 8),
        Text(l10n.tray_exit),
      ],
    );
  }
}
