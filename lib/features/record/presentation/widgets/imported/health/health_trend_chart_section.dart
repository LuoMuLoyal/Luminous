import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/providers/surface.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/health_trend_charts.dart';
import 'package:luminous/features/record/presentation/widgets/shared/copy.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Section adapter for the `health.trend_chart` component.
///
/// Plots the first available record trend with the vendored HealthPi line
/// chart (MIT); empty trends return null so the host removes the card.
class HealthTrendChartSection extends ConsumerWidget {
  const HealthTrendChartSection({super.key});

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
    final values = trend.points;
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final pad = (maxValue - minValue).abs() * 0.15 + 0.1;

    return FCard(
      key: const Key('health-trend-chart-card'),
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
            SizedBox(
              height: 140,
              width: double.infinity,
              child: HealthLineChart(
                values: values,
                color: trend.color.solid(context),
                yRange: (minValue - pad, maxValue + pad),
                yLabel: (value) => value.toStringAsFixed(1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
