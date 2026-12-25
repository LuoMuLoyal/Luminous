import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/health_data/presentation/widgets/activity/sleep_summary_section.dart';
import 'package:luminous/features/health_data/presentation/widgets/activity/week_bars_section.dart';
import 'package:luminous/features/health_data/presentation/widgets/calendar/record_heatmap.dart';
import 'package:luminous/features/health_data/presentation/widgets/health/health_goal_ring_section.dart';
import 'package:luminous/features/health_data/presentation/widgets/health/health_sleep_chart_section.dart';
import 'package:luminous/features/health_data/presentation/widgets/health/health_trend_chart_section.dart';
import 'package:luminous/features/health_data/presentation/widgets/health/trend_bar_section.dart';
import 'package:luminous/features/health_data/presentation/widgets/health/water/drop_gauge_section.dart';
import 'package:luminous/features/health_data/presentation/widgets/hydration/hydration_section.dart';
import 'package:luminous/features/health_data/presentation/widgets/vitals/weight_trend_section.dart';

/// health-kit 组件 id。record 表面仍把这些 id 列在 owned 里。
const healthHeatmapId = ComponentId('calendar.heatmap');
const healthHydrationId = ComponentId('water.hydration_tile');
const healthWaterDropGaugeId = ComponentId('water.drop_gauge');
const healthGoalRingId = ComponentId('health.goal_ring');
const healthTrendChartId = ComponentId('health.trend_chart');
const healthWeekBarsId = ComponentId('water.week_bars');
const healthBarChartId = ComponentId('health.bar_chart');
const healthSleepChartId = ComponentId('health.sleep_chart');
const healthWeightTrendId = ComponentId('vitals.weight_trend');
const healthSleepSummaryId = ComponentId('sleep.summary_card');

/// 把 health_data 的 health-kit 组件注册进 [registry]。
///
/// [registerHealthKit] 对应官方内置导入组件包 `luminous.health-kit`。
/// 为 false 时跳过对应描述符，布局里仍引用它们的条目会按未知 id 降级跳过。
void registerHealthDataComponents(
  ComponentRegistry registry, {
  bool registerHealthKit = true,
}) {
  if (!registerHealthKit) return;
  registry.registerDescriptor(const _HeatmapComponent());
  registry.registerDescriptor(const _HydrationComponent());
  registry.registerDescriptor(const _WaterDropGaugeComponent());
  registry.registerDescriptor(const _GoalRingComponent());
  registry.registerDescriptor(const _HealthTrendComponent());
  registry.registerDescriptor(const _WeekBarsComponent());
  registry.registerDescriptor(const _TrendBarComponent());
  registry.registerDescriptor(const _SleepChartComponent());
  registry.registerDescriptor(const _WeightTrendComponent());
  registry.registerDescriptor(const _SleepSummaryComponent());
}

class _HeatmapComponent extends ComponentDescriptor<NoComponentConfig> {
  const _HeatmapComponent();

  @override
  ComponentId get id => healthHeatmapId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const RecordHeatmapSection();
}

class _HydrationComponent extends ComponentDescriptor<NoComponentConfig> {
  const _HydrationComponent();

  @override
  ComponentId get id => healthHydrationId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const HydrationSection();
}

class _WaterDropGaugeComponent extends ComponentDescriptor<NoComponentConfig> {
  const _WaterDropGaugeComponent();

  @override
  ComponentId get id => healthWaterDropGaugeId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const WaterDropGaugeSection();
}

class _GoalRingComponent extends ComponentDescriptor<NoComponentConfig> {
  const _GoalRingComponent();

  @override
  ComponentId get id => healthGoalRingId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const HealthGoalRingSection();
}

class _HealthTrendComponent extends ComponentDescriptor<NoComponentConfig> {
  const _HealthTrendComponent();

  @override
  ComponentId get id => healthTrendChartId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const HealthTrendChartSection();
}

class _WeekBarsComponent extends ComponentDescriptor<NoComponentConfig> {
  const _WeekBarsComponent();

  @override
  ComponentId get id => healthWeekBarsId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const WeekBarsSection();
}

class _TrendBarComponent extends ComponentDescriptor<NoComponentConfig> {
  const _TrendBarComponent();

  @override
  ComponentId get id => healthBarChartId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const TrendBarSection();
}

class _SleepChartComponent extends ComponentDescriptor<NoComponentConfig> {
  const _SleepChartComponent();

  @override
  ComponentId get id => healthSleepChartId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const HealthSleepChartSection();
}

class _WeightTrendComponent extends ComponentDescriptor<NoComponentConfig> {
  const _WeightTrendComponent();

  @override
  ComponentId get id => healthWeightTrendId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const WeightTrendSection();
}

class _SleepSummaryComponent extends ComponentDescriptor<NoComponentConfig> {
  const _SleepSummaryComponent();

  @override
  ComponentId get id => healthSleepSummaryId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget? build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) => const SleepSummarySection();
}
