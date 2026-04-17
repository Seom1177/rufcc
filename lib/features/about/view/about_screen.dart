import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/features/about/view/widgets/acknowledgment_link_widget.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/core/widgets/container_rufcc.dart';
import 'package:rufcc/features/about/view/widgets/requirements_widget.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return SingleChildScrollView(
      child: Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header section
          Row(
            spacing: 12,
            children: [
              Icon(
                LucideIcons.hexagon,
                size: 32,
                color: theme.colorScheme.primary,
              ),
              SelectableText(
                'Ruf Control Center',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),

          // Description Card
          ContainerRufcc(
            child: Column(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Icon(
                      LucideIcons.cpu,
                      size: 20,
                      color: theme.colorScheme.secondary,
                    ),
                    Text(
                      l10n.screen_about,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SelectableText(
                  l10n.about_description,
                  textAlign: TextAlign.justify,
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),

          // Requirements Section
          const RequirementsWidget(),

          // Acknowledgments Section
          Column(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                l10n.about_thanks_title,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              ContainerRufcc(
                child: Column(
                  spacing: 12,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AcknowledgmentLink(
                      label: 'Asus-Linux Team',
                      url: 'https://asus-linux.org/',
                    ),
                    const AcknowledgmentLink(
                      label: 'Flutter Team',
                      url: 'https://flutter.dev/',
                    ),
                    const AcknowledgmentLink(
                      label: 'Rinf',
                      url: 'https://github.com/cunarist/rinf',
                    ),
                    const Divider(),
                    SelectableText(
                      '${l10n.about_thanks_footer}💙 \n${DateTime.now().year}',
                      style: textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
