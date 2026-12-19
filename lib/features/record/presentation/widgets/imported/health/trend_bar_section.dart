import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/providers/surface.dart';
import 'package:luminous/features/record/presentation/widgets/imported/activity/step_bars.dart';
import 'package:luminous/features/record/presentation/widgets/shared/copy.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `health.bar_chart` component.
///
/// Maps the first available record trend points to the vendored FITNS
/// [StepBars] chart (MIT); empty trends return null.
class TrendBarSection extends ConsumerWidget {
  const TrendBarSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(recordSurfaceStateProvider).dataOrNull;
    if (dashboard == null || dashboard.trends.isEmpty) {
      return const SizedBox.shrink();
    }
    final trend = dashboard.trends.first;
    if (trend.points.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final values = [for (final value in trend.points) value.round()];

    return FCard(
      key: const Key('trend-bar-card'),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              recordCopy(l10n, trend.titleKey),
              style: theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: Spacing.md),
            StepBars(
              values: values,
              labelFor: (_) => null,
              describe: (index) => '${values[index]}',
              height: 130,
            ),
          ],
        ),
      ),
    );
  }
}
