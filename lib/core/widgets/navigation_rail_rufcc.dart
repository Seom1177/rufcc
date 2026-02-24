import 'package:flutter/material.dart';
import 'package:rufcc/core/routing/routes_helper.dart';
import 'package:rufcc/core/utils/oem_utils.dart';
import 'package:rufcc/l10n/app_localizations.dart';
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final oemRoutes = this.oemRoutes;
    final hasOemRoutes = oemRoutes != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 10, left: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCirc,
        width: expanded ? 200 : 75,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final shouldShowText = constraints.maxWidth >= _minWidthForText;

            return ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                color: colorScheme.surfaceContainerLow,
                child: Column(
                  children: [
                    // Banner section
                    _buildBanner(shouldShowText, context),

                    // Scrollable content
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            // General section
                            _buildSectionHeader(
                              AppLocalizations.of(context)!.general,
                              colorScheme,
                              shouldShowText,
                            ),

                            ...baseRoutes.asMap().entries.map((entry) {
                              final routeIndex = routes.indexOf(entry.value);
                              return _buildNavItem(
                                route: entry.value,
                                index: routeIndex,
                                isSelected: routeIndex == selectedIndex,
                                colorScheme: colorScheme,
                                shouldShowText: shouldShowText,
                                context: context,
                              );
                            }),

                            // OEM section (if exists)
                            if (hasOemRoutes) ...[
                              _buildDivider(colorScheme),
                              _buildSectionHeader(
                                AppLocalizations.of(context)!.asus_features,
                                colorScheme,
                                shouldShowText,
                              ),

                              ...oemRoutes.asMap().entries.map((entry) {
                                final routeIndex = routes.indexOf(entry.value);
                                return _buildNavItem(
                                  route: entry.value,
                                  index: routeIndex,
                                  isSelected: routeIndex == selectedIndex,
                                  colorScheme: colorScheme,
                                  shouldShowText: shouldShowText,
                                  context: context,
                                );
                              }),
                            ],

                            // App section
                            _buildDivider(colorScheme),
                            _buildSectionHeader(
                              AppLocalizations.of(context)!.app_related,
                              colorScheme,
                              shouldShowText,
                            ),

                            ...finalRoutes.asMap().entries.map((entry) {
                              final routeIndex = routes.indexOf(entry.value);
                              return _buildNavItem(
                                route: entry.value,
                                index: routeIndex,
                                isSelected: routeIndex == selectedIndex,
                                colorScheme: colorScheme,
                                shouldShowText: shouldShowText,
                                context: context,
                              );
                            }),
                          ],
                        ),
                      ),
                    ),

                    // Exit button at bottom
                    _buildExitButton(shouldShowText),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBanner(bool shouldShowText, BuildContext context) {
    final banner = getVendorImageRoute(
      rust.SystemInfoSignal.latestRustSignal?.message.vendor,
    );
    final double dpr = MediaQuery.of(context).devicePixelRatio;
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
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    ColorScheme colorScheme,
    bool shouldShowText,
  ) {
    if (!shouldShowText) return const SizedBox.shrink();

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

  Widget _buildDivider(ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Divider(color: colorScheme.outlineVariant, thickness: 1),
    );
  }

  Widget _buildNavItem({
    required MyRoutes route,
    required int index,
    required bool isSelected,
    required ColorScheme colorScheme,
    required bool shouldShowText,
    required BuildContext context,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: () => onDestinationSelected(index),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.secondaryContainer
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: shouldShowText
              ? _buildExpandedItem(route, isSelected, colorScheme, context)
              : _buildCollapsedItem(route, isSelected, colorScheme),
        ),
      ),
    );
  }

  Widget _buildExpandedItem(
    MyRoutes route,
    bool isSelected,
    ColorScheme colorScheme,
    BuildContext context,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          IconTheme(
            data: IconThemeData(
              color: isSelected
                  ? colorScheme.onSecondaryContainer
                  : colorScheme.onSurfaceVariant,
              size: 24,
            ),
            child: route.icon,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRect(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  getIntlNameRoute(route, AppLocalizations.of(context)!),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected
                        ? colorScheme.onSecondaryContainer
                        : colorScheme.onSurfaceVariant,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollapsedItem(
    MyRoutes route,
    bool isSelected,
    ColorScheme colorScheme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: IconTheme(
        data: IconThemeData(
          color: isSelected
              ? colorScheme.onSecondaryContainer
              : colorScheme.onSurfaceVariant,
          size: 24,
        ),
        child: route.icon,
      ),
    );
  }

  Widget _buildExitButton(bool shouldShowText) {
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
              ? const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Exit'),
                  ],
                )
              : const Icon(Icons.logout),
        ),
      ),
    );
  }
}
