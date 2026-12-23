import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/features/record/domain/entities/extensions/med_stock.dart';
import 'package:luminous/features/record/presentation/providers/imported/meds.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/editors/stock_editor.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/medicine_card.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/taper/accent_palette.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `drug.stock_card` component.
///
/// Lists `/api/v1/meds/stock` rows as compact medication cards with remaining
/// stock; tapping a card opens the stock editor. Hides when there is no stock
/// data so the surface never invents placeholder medications.
class MedicineCardSection extends ConsumerWidget {
  const MedicineCardSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stock = ref.watch(importedMedStockProvider).asData?.value;
    if (stock == null || stock.items.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final items = stock.items;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0) const SizedBox(height: Spacing.sm),
            _buildCard(
              context,
              item: items[index],
              index: index,
              l10n: l10n,
              locale: locale,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required MedStockItem item,
    required int index,
    required AppLocalizations l10n,
    required String locale,
  }) {
    final stock = item.stock;
    final total = item.total;
    final String stockLabel;
    if (stock != null && total != null) {
      stockLabel = l10n.recordMedicineCardStockBoth(stock, total);
    } else if (stock != null) {
      stockLabel = l10n.recordMedicineCardStock(stock);
    } else {
      stockLabel = l10n.recordMedicineCardStockUnset;
    }
    final refillAt = item.refillAt;
    final refillLabel = refillAt == null
        ? null
        : l10n.recordMedicineCardRefill(
            DateFormat.MMMd(locale).format(refillAt.toLocal()),
          );
    final strengthText = item.strength?.trim();
    final semanticsLabel = <String>[
      item.name,
      if (strengthText != null && strengthText.isNotEmpty) strengthText,
      stockLabel,
      ?refillLabel,
    ].join(' · ');

    return MedicineCard(
      key: Key('medicine-card-${item.medId}'),
      name: item.name,
      strength: item.strength,
      accent: AccentPalette.at(index).fill,
      stockLabel: stockLabel,
      refillLabel: refillLabel,
      semanticsLabel: semanticsLabel,
      onTap: () => unawaited(showStockEditorSheet(context, item: item)),
    );
  }
}
