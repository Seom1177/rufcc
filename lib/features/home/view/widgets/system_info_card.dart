import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/features/system/cubit/system_cubit.dart';
import 'package:rufcc/vendor/utils/asset_utils.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;
import 'hardware_info_row.dart';

class SystemInfoCard extends StatelessWidget {
  const SystemInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final osInfo = context.select<SystemCubit, rust.OsInfo>(
      (cubit) => cubit.state.osInfo,
    );
    final vendor = context.select<SystemCubit, rust.Vendor>(
      (cubit) => cubit.state.vendor,
    );
    final routeImage = getLaptopModelImageRoute(vendor);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Image Container
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final double logicalHeight =
                          constraints.maxWidth * (9 / 16);
                      final double dpr = MediaQuery.of(
                        context,
                      ).devicePixelRatio;
                      return Image.asset(
                        routeImage,
                        fit: BoxFit.fitHeight,
                        cacheHeight: (logicalHeight * dpr).round(),
                        filterQuality: FilterQuality.high,
                      );
                    },
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          colorScheme.surface.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 20,
                    child: Text(
                      vendor.productFamily,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Info Details
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  HardwareInfoRow(
                    icon: Icons.developer_board_rounded,
                    label: AppLocalizations.of(context)!.board_name,
                    value: vendor.boardName,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    child: Divider(height: 1),
                  ),
                  HardwareInfoRow(
                    icon: LucideIcons.terminal,
                    label: AppLocalizations.of(context)!.bios_version,
                    value: vendor.biosVersion,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    child: Divider(height: 1),
                  ),
                  HardwareInfoRow(
                    icon: LucideIcons.monitorCog,
                    label: AppLocalizations.of(context)!.os_name,
                    value: osInfo.name,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    child: Divider(height: 1),
                  ),
                  HardwareInfoRow(
                    icon: LucideIcons.history,
                    label: AppLocalizations.of(context)!.os_version,
                    value: osInfo.version,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    child: Divider(height: 1),
                  ),
                  HardwareInfoRow(
                    icon: LucideIcons.layoutTemplate,
                    label: AppLocalizations.of(context)!.session_type,
                    value: osInfo.sessionType,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
