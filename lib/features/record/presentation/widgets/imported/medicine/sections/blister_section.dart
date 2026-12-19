import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/providers/imported/meds.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/blister_strip.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/editors/stock_editor.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/taper/accent_palette.dart';
import 'package:luminous/features/record/presentation/widgets/imported/shared/touch_target.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `drug.blister_strip` component.
///
/// Uses Lucent `/api/v1/meds/stock` rows as the current-medication list. A
/// filled slot opens the stock editor for that medicine; an empty list still
/// links to the Medicine tab where current medicines are managed.
class BlisterStripSection extends ConsumerWidget {
  const BlisterStripSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stock = ref.watch(importedMedStockProvider).asData?.value;
    if (stock == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    if (stock.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: Spacing.md),
        child: FCard(
          key: const Key('medicine-blister-empty-card'),
          child: Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.recordStockEmptyTitle,
                  style: context.theme.typography.body.md.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: Spacing.xs),
                Text(
                  l10n.recordStockEmptyBody,
                  style: context.theme.typography.body.xs.copyWith(
                    color: SemanticColor.neutral.solid(context),
                  ),
                ),
                const SizedBox(height: Spacing.md),
                ImportedTouchTarget(
                  child: FButton(
                    key: const Key('medicine-blister-manage-button'),
                    variant: FButtonVariant.outline,
                    onPress: () => context.go('/medicine'),
                    child: Text(
                      l10n.recordStockManageAction,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final visible = stock.items.take(7).toList(growable: false);
    final slots = <BlisterSlot>[
      for (var index = 0; index < 7; index++)
        if (index < visible.length)
          BlisterSlot.filled(
            id: visible[index].medId,
            name: visible[index].name,
            accent: AccentPalette.at(index).fill,
          )
        else
          const BlisterSlot.empty(),
    ];
    final data = BlisterStripData(
      slots: slots,
      overflow: stock.items.length > 7 ? stock.items.length - 7 : 0,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: BlisterStrip(
        key: const Key('medicine-blister-strip'),
        data: data,
        emptySlotSemanticsLabel: l10n.recordBlisterEmptySlotSemantics,
        filledSemanticsBuilder: l10n.recordBlisterFilledSemantics,
        overflowLabelBuilder: l10n.recordBlisterOverflow,
        onEmptyTap: () => context.go('/medicine'),
        onFilledTap: (slot) {
          final id = slot.id;
          if (id == null) return;
          for (final item in stock.items) {
            if (item.medId == id) {
              unawaited(showStockEditorSheet(context, item: item));
              return;
            }
          }
        },
      ),
    );
  }
}
