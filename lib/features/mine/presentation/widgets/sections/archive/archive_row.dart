import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/app/composition/snapshot/health_context.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/widgets/auth/required_dialog.dart';
import 'package:luminous/core/widgets/common/control/divider.dart';
import 'package:luminous/core/widgets/common/dialog/sheet_drag_handle.dart';
import 'package:luminous/features/health_context/domain/entities/snapshot.dart';
import 'package:luminous/features/mine/domain/entities/dashboard.dart';
import 'package:luminous/features/mine/presentation/utils/archive_handlers.dart';
import 'package:luminous/features/mine/presentation/utils/mine_visuals.dart';
import 'package:luminous/features/mine/presentation/widgets/shared/components.dart';
import 'package:luminous/features/mine/presentation/widgets/shared/copy.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ArchiveRow extends ConsumerWidget with FTileMixin {
  const ArchiveRow({
    super.key,
    required this.entry,
    required this.dashboard,
    this.subtitleOverride,
  });

  final MineArchiveEntry entry;
  final MineDashboard dashboard;
  final String? subtitleOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final statusKey = entry.statusKey ?? _derivedStatusKey();
    final typography = context.theme.typography;
    final (icon, accent) = MineVisuals.archiveEntry(entry.titleKey);

    final tile = FTile(
      prefix: Icon(icon, color: accent.solid(context), size: IconSizeTokens.lg),
      title: Text(
        mineCopy(l10n, entry.titleKey),
        style: typography.body.md.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        subtitleOverride ?? mineCopy(l10n, entry.subtitleKey),
        style: typography.body.xs.copyWith(
          color: SemanticColor.neutral.solid(context),
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      details: statusKey == null
          ? null
          : Text(
              mineCopy(l10n, statusKey),
              style: typography.body.xs.copyWith(
                color: statusKey == MineCopyKey.archiveNeedsFill
                    ? SemanticColor.warning.solid(context)
                    : SemanticColor.neutral.solid(context),
                fontWeight: FontWeight.w700,
              ),
            ),
      suffix: const Icon(SemanticIcons.actionNext),
      onPress: () {
        unawaited(_handleTap(context, ref));
      },
    );

    final editRoute = entry.route ?? fallbackArchiveRoute(entry.titleKey);

    return FContextMenu.tiles(
      // ignore: sort_child_properties_last
      child: tile,
      menu: [
        FTileGroup(
          children: [
            FTile(
              title: Text(l10n.mineArchiveViewDetailAction),
              onPress: () => unawaited(_handleTap(context, ref)),
            ),
            if (editRoute != null)
              FTile(
                title: Text(l10n.mineArchiveEditAction),
                onPress: () =>
                    unawaited(pushAuthRequiredRoute(context, editRoute)),
              ),
          ],
        ),
      ],
    );
  }

  MineCopyKey? _derivedStatusKey() {
    return switch (entry.titleKey) {
      MineCopyKey.archiveMedicineTitle =>
        dashboard.profile.currentMedicineCount > 0
            ? MineCopyKey.archiveCompleted
            : MineCopyKey.archiveNeedsFill,
      _ => null,
    };
  }

  int _recordCount() {
    return switch (entry.titleKey) {
      MineCopyKey.archiveAllergyTitle => dashboard.profile.allergyCount,
      MineCopyKey.archiveConditionTitle => dashboard.profile.conditionCount,
      MineCopyKey.archiveMedicineTitle =>
        dashboard.profile.currentMedicineCount,
      _ => 0,
    };
  }

  Future<void> _handleTap(BuildContext context, WidgetRef ref) async {
    final route = entry.route ?? fallbackArchiveRoute(entry.titleKey);
    if (route == null) {
      final l10n = context.l10n;
      showMineToast(context, mineCopy(l10n, entry.titleKey));
      return;
    }

    // When there are existing records, show a list bottom sheet first.
    // Medicines also check the sheet when only archived rows exist, so stopped
    // medicines stay reachable even with zero active ones.
    if (_recordCount() > 0 ||
        entry.titleKey == MineCopyKey.archiveMedicineTitle) {
      final l10n = context.l10n;
      HealthContextSnapshot? snapshot;
      try {
        snapshot = await ref.read(healthContextSnapshotProvider.future);
      } catch (e) {
        appTalker.warning('MineArchive: healthContextSnapshot load failed: $e');
        // If snapshot fails to load, fall through to direct navigation.
      }
      if (snapshot != null && _hasRecords(snapshot) && context.mounted) {
        _showRecordListSheet(context, route, snapshot, l10n);
        return;
      }
    }

    if (context.mounted) {
      unawaited(pushAuthRequiredRoute(context, route));
    }
  }

  bool _hasRecords(HealthContextSnapshot snapshot) {
    return switch (entry.titleKey) {
      MineCopyKey.archiveAllergyTitle => snapshot.allergies.isNotEmpty,
      MineCopyKey.archiveConditionTitle => snapshot.conditions.isNotEmpty,
      MineCopyKey.archiveMedicineTitle =>
        snapshot.currentMedicines.isNotEmpty ||
            snapshot.archivedMedicines.isNotEmpty,
      _ => false,
    };
  }

  void _showRecordListSheet(
    BuildContext context,
    String newRoute,
    HealthContextSnapshot snapshot,
    AppLocalizations l10n,
  ) {
    final records = _collectRecords(snapshot, l10n);

    unawaited(
      showFSheet<void>(
        context: context,
        side: FLayout.btt,
        builder: (sheetContext) => SheetSurface(
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Spacing.lg,
                    Spacing.lg,
                    Spacing.lg,
                    Spacing.sm,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          mineCopy(l10n, entry.titleKey),
                          style: context.theme.typography.body.lg.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      FButton.icon(
                        variant: FButtonVariant.ghost,
                        onPress: () => Navigator.of(sheetContext).pop(),
                        child: const Icon(
                          SemanticIcons.actionClose,
                          size: IconSizeTokens.md,
                        ),
                      ),
                    ],
                  ),
                ),
                const AppDivider(),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.lg,
                      vertical: Spacing.sm,
                    ),
                    itemCount: records.length,
                    separatorBuilder: (_, _) => const AppDivider(),
                    itemBuilder: (context, index) {
                      final record = records[index];
                      return ArchiveRecordListTile(
                        title: record.title,
                        subtitle: record.subtitle,
                        statusLabel: record.statusLabel,
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          unawaited(
                            pushAuthRequiredRoute(context, record.editRoute),
                          );
                        },
                      );
                    },
                  ),
                ),
                const AppDivider(),
                Padding(
                  padding: const EdgeInsets.all(Spacing.lg),
                  child: FButton(
                    variant: FButtonVariant.outline,
                    onPress: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(pushAuthRequiredRoute(context, newRoute));
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(SemanticIcons.actionAdd, size: 16),
                        const SizedBox(width: Spacing.sm),
                        Text(l10n.mineArchiveAddNewAction),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<ArchiveRecordItem> _collectRecords(
    HealthContextSnapshot snapshot,
    AppLocalizations l10n,
  ) {
    return switch (entry.titleKey) {
      MineCopyKey.archiveAllergyTitle =>
        snapshot.allergies
            .map(
              (a) => ArchiveRecordItem(
                title: a.label,
                subtitle: a.reaction,
                editRoute: '/mine/allergy/${a.id}/edit',
              ),
            )
            .toList(),
      MineCopyKey.archiveConditionTitle =>
        snapshot.conditions
            .map(
              (c) => ArchiveRecordItem(
                title: c.label,
                subtitle: c.note,
                editRoute: '/mine/condition/${c.id}/edit',
              ),
            )
            .toList(),
      MineCopyKey.archiveMedicineTitle => [
        ...snapshot.currentMedicines.map(
          (m) => ArchiveRecordItem(
            title: m.displayName,
            subtitle: m.strengthText ?? m.doseText,
            editRoute: '/mine/medicine/${m.id}/edit',
          ),
        ),
        ...snapshot.archivedMedicines.map(
          (m) => ArchiveRecordItem(
            title: m.displayName,
            subtitle: m.endedAt == null
                ? (m.strengthText ?? m.doseText)
                : '${l10n.mineArchiveMedicineEndedPrefix} ${m.endedAt}',
            statusLabel: l10n.mineArchiveMedicineArchivedLabel,
            editRoute: '/mine/medicine/${m.id}/edit',
          ),
        ),
      ],
      _ => const [],
    };
  }
}

class ArchiveRecordListTile extends StatelessWidget {
  const ArchiveRecordListTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.statusLabel,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? statusLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = context.theme.typography;
    final subtitleText = subtitle;
    return FTappable(
      onPress: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: Spacing.md,
          horizontal: Spacing.xs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: typography.body.sm.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitleText != null && subtitleText.isNotEmpty) ...[
                    const SizedBox(height: Spacing.xs),
                    Text(
                      subtitleText,
                      style: typography.body.xs.copyWith(
                        color: SemanticColor.neutral.solid(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (statusLabel != null) ...[
              const SizedBox(width: Spacing.sm),
              Text(
                statusLabel!,
                style: typography.body.xs.copyWith(
                  color: SemanticColor.neutral.solid(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(width: Spacing.sm),
            Icon(
              SemanticIcons.actionNext,
              size: 18,
              color: SemanticColor.neutral.solid(context),
            ),
          ],
        ),
      ),
    );
  }
}

class ArchiveRecordItem {
  const ArchiveRecordItem({
    required this.title,
    this.subtitle,
    this.statusLabel,
    required this.editRoute,
  });

  final String title;
  final String? subtitle;
  final String? statusLabel;
  final String editRoute;
}
