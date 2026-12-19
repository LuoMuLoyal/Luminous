import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/providers/imported/meds.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/blister_strip.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/taper/accent_palette.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `medicine.blister_strip` component.
///
/// Uses Lucent `/api/v1/meds/stock` rows as the current-medication list. An
/// empty stock list hides the strip instead of drawing seven fake empty wells.
class BlisterStripSection extends ConsumerWidget {
  const BlisterStripSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stock = ref.watch(importedMedStockProvider).asData?.value;
    if (stock == null || stock.items.isEmpty) {
      return const SizedBox.shrink();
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
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: BlisterStrip(
        key: const Key('medicine-blister-strip'),
        data: data,
        emptySlotSemanticsLabel: l10n.recordBlisterEmptySlotSemantics,
        filledSemanticsBuilder: l10n.recordBlisterFilledSemantics,
        overflowLabelBuilder: l10n.recordBlisterOverflow,
        onEmptyTap: () => context.go('/medicine'),
        onFilledTap: (_) => context.go('/medicine'),
      ),
    );
  }
}
