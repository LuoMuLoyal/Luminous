import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/widgets/common/control/settings/label.dart';
import 'package:luminous/features/settings/presentation/widgets/navigation_tile.dart';
import 'package:material_ui/material_ui.dart';

/// About section: help and about links.
class AboutSection extends ConsumerWidget {
  const AboutSection({super.key, required this.signedIn});

  final bool signedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(label: l10n.settingsAboutSectionTitle),
        SizedBox(height: context.titleContentGap),
        FTileGroup(
          physics: const NeverScrollableScrollPhysics(),
          divider: FItemDivider.full,
          children: [
            SettingsNavigationTile(
              tileKey: const Key('settings-row-help'),
              icon: SemanticIcons.actionHelp,
              title: l10n.mineSettingHelpTitle,
              onTap: () => context.push(Routes.settingsHelp),
            ),
            SettingsNavigationTile(
              tileKey: const Key('settings-row-about'),
              icon: SemanticIcons.statusInfo,
              title: l10n.mineSettingAboutTitle,
              onTap: () => context.push(Routes.settingsAbout),
            ),
          ],
        ),
      ],
    );
  }
}
