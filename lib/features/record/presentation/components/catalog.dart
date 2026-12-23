import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/presentation/widgets/imported/activity/sleep_summary_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/activity/week_bars_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/calendar/record_heatmap.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/sections/calendar_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/sections/flow_picker_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/sections/phase_cards_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/sections/symptom_chips_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/habit/progress_ring_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/health_goal_ring_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/health_sleep_chart_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/health_trend_chart_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/trend_bar_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/water/drop_gauge_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/biomarker_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/comparison_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/document_row_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/result_rows_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/timeline_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/trend_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/vital_trend_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/meal/hydration_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/meal/meal_nutrition_card.dart';
import 'package:luminous/features/record/presentation/widgets/imported/meal/plan_summary_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/meal/sections/meal_macro_breakdown_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/meal/sections/meal_nutrient_target_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/sections/blister_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/sections/history_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/sections/medicine_card_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/sections/taper_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/vitals/weight_trend_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/workout/body_map_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/workout/exercise_library.dart';
import 'package:luminous/features/record/presentation/widgets/imported/workout/workout_progress_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/workout/workout_route_section.dart';
import 'package:luminous/features/record/presentation/widgets/sections/dashboard/calendar/section.dart';
import 'package:luminous/features/record/presentation/widgets/sections/dashboard/date_section.dart';
import 'package:luminous/features/record/presentation/widgets/sections/dashboard/filter/panel_section.dart';
import 'package:luminous/features/record/presentation/widgets/sections/dashboard/filter/section.dart';
import 'package:luminous/features/record/presentation/widgets/sections/detail/timeline_section.dart';
import 'package:luminous/features/record/presentation/widgets/sections/mini_trend/panel.dart';
import 'package:luminous/features/record/presentation/widgets/sections/quick_entry/new_entry_section.dart';
import 'package:luminous/features/record/presentation/widgets/sections/quick_entry/quick_action_section.dart';
import 'package:luminous/shared/domain/composition/ids.dart';

/// `record` 表面的组件。
///
/// 每个组件是对页面上一个区块的适配：区块自己从
/// `recordSurfaceStateProvider` 取数据、自己完成交互，适配器只负责 id、是否
/// 可见以及「现在没东西可显示」的回答。
///
/// id 形如 `<domain>.<view>`，**不含 tab 名**——首段说的是「显示什么」，这样同一个
/// 组件日后可以挂到别的表面上（例如 `timeline.daily` 挂到回顾页）。
///
/// `build` 返回 `null` 表示「连我的间距一起跳过」，手写页面因此不再需要为每个
/// 条件可见区块准备 `SizedBox.shrink()` 占位。
const recordDateId = ComponentId('calendar.strip');
const recordQuickEntryId = ComponentId('quick_entry.daily');
const recordFilterId = ComponentId('filter.types');
const recordMiniTrendId = ComponentId('trend.mini');
const recordTimelineId = ComponentId('timeline.daily');
const recordCalendarId = ComponentId('calendar.month');
const recordNewEntryId = ComponentId('quick_entry.panel');
const recordFilterPanelId = ComponentId('filter.panel');

/// Imported open-source widgets, gated per official builtin plugin:
/// `luminous.health-kit`, `luminous.meal-kit`, `luminous.workout-kit`.
/// They stay out of the default layout and appear as opt-in catalog choices.
const recordHeatmapId = ComponentId('calendar.heatmap');
const recordBodyMapId = ComponentId('body.anatomy_map');
const recordExerciseLibraryId = ComponentId('workout.exercise_library');
const recordMealNutritionId = ComponentId('meal.nutrition_card');
const recordMeasurementProgressId = ComponentId('trend.measurement_progress');
const recordHydrationId = ComponentId('water.hydration_tile');
const recordWaterDropGaugeId = ComponentId('water.drop_gauge');
const recordHabitProgressRingId = ComponentId('habit.progress_ring');
const recordGoalRingId = ComponentId('health.goal_ring');
const recordHealthTrendId = ComponentId('health.trend_chart');
const recordWeekBarsId = ComponentId('water.week_bars');
const recordTrendBarId = ComponentId('health.bar_chart');
const recordMealMacroId = ComponentId('meal.macro_breakdown');
const recordMealPlanSummaryId = ComponentId('meal.plan_summary');
const recordNutrientTargetId = ComponentId('meal.nutrient_target_bars');
const recordSleepChartId = ComponentId('health.sleep_chart');
const recordWeightTrendId = ComponentId('vitals.weight_trend');
const recordSleepSummaryId = ComponentId('sleep.summary_card');
const recordTrailPreviewId = ComponentId('workout.route_preview');
const recordLabTrendId = labTrendBandId;
const recordLabResultRowsId = labResultRowsId;
const recordLabDocumentRowId = labDocumentRowId;
const recordLabTimelineId = timelineDocumentsId;
const recordLabBiomarkerId = labBiomarkerCardId;
const recordLabComparisonId = labComparisonTableId;
const recordLabVitalTrendId = vitalsTrendChartId;
const recordBlisterStripId = drugBlisterStripId;
const recordDrugStockCardId = drugStockCardId;
const recordTaperTimelineId = doseTaperTimelineId;
const recordDoseHistoryCalendarId = doseHistoryCalendarId;
const recordCycleCalendarId = cycleCalendarId;
const recordCycleSymptomChipsId = cycleSymptomChipsId;
const recordCycleFlowPickerId = cycleFlowPickerId;
const recordCyclePhaseCardsId = cyclePhaseCardsId;

/// Surface definition: record 表面可以挂载哪些组件、默认显示什么。
///
/// 默认布局是「手机上的区块顺序」，桌面端在此基础上多出两个原本只存在于手写
/// 桌面布局里的面板（月历、新建录入）——见下方 placements 的注释。
const recordSurfaceDefinition = SurfaceDefinition(
  surface: SurfaceId.record,
  owned: [
    recordDateId,
    recordQuickEntryId,
    recordMiniTrendId,
    recordFilterId,
    recordTimelineId,
    recordCalendarId,
    recordNewEntryId,
    recordFilterPanelId,
    recordHeatmapId,
    recordBodyMapId,
    recordExerciseLibraryId,
    recordMealNutritionId,
    recordMealPlanSummaryId,
    recordMeasurementProgressId,
    recordHydrationId,
    recordWaterDropGaugeId,
    recordHabitProgressRingId,
    recordGoalRingId,
    recordHealthTrendId,
    recordWeekBarsId,
    recordTrendBarId,
    recordMealMacroId,
    recordNutrientTargetId,
    recordSleepChartId,
    recordWeightTrendId,
    recordSleepSummaryId,
    recordTrailPreviewId,
    recordLabTrendId,
    recordLabResultRowsId,
    recordLabDocumentRowId,
    recordLabTimelineId,
    recordLabBiomarkerId,
    recordLabComparisonId,
    recordLabVitalTrendId,
    recordBlisterStripId,
    recordDrugStockCardId,
    recordTaperTimelineId,
    recordDoseHistoryCalendarId,
    recordCycleCalendarId,
    recordCycleSymptomChipsId,
    recordCycleFlowPickerId,
    recordCyclePhaseCardsId,
  ],
  defaultLayout: SurfaceLayout(
    placements: [
      ComponentPlacement(id: recordDateId, size: ComponentSize.compact),
      // 月历只在桌面出现：手机端顶部已有日期条，再放一个整月网格会把首屏挤满。
      ComponentPlacement(id: recordCalendarId, size: ComponentSize.compact),
      ComponentPlacement(id: recordQuickEntryId, size: ComponentSize.compact),
      ComponentPlacement(id: recordMiniTrendId, size: ComponentSize.compact),
      // Desktop renders two columns and `regular` spans both, so the filter
      // chips and the entry timeline only sit side by side when compact.
      ComponentPlacement(id: recordFilterId, size: ComponentSize.compact),
      ComponentPlacement(id: recordNewEntryId, size: ComponentSize.compact),
      ComponentPlacement(id: recordFilterPanelId, size: ComponentSize.compact),
      ComponentPlacement(id: recordTimelineId, size: ComponentSize.compact),
    ],
  ),
);

/// 把 record 的每个组件注册进 [registry]。
///
/// [registerHealthKit] / [registerMealKit] / [registerWorkoutKit] 分别对应
/// 三个官方内置导入组件包（`luminous.health-kit` / `luminous.meal-kit` /
/// `luminous.workout-kit`）。为 false 时跳过对应描述符，布局里仍引用它们的
/// 条目会按未知 id 降级跳过。
void registerRecordComponents(
  ComponentRegistry registry, {
  bool registerHealthKit = true,
  bool registerMealKit = true,
  bool registerWorkoutKit = true,
  bool registerLabsKit = true,
  bool registerMedsKit = true,
  bool registerCycleKit = true,
}) {
  registry.registerDescriptor(const _DateComponent());
  registry.registerDescriptor(const _QuickEntryComponent());
  registry.registerDescriptor(const _MiniTrendComponent());
  registry.registerDescriptor(const _FilterComponent());
  registry.registerDescriptor(const _TimelineComponent());
  registry.registerDescriptor(const _CalendarComponent());
  registry.registerDescriptor(const _NewEntryComponent());
  registry.registerDescriptor(const _FilterPanelComponent());
  if (registerHealthKit) {
    registry.registerDescriptor(const _HeatmapComponent());
    registry.registerDescriptor(const _MeasurementProgressComponent());
    registry.registerDescriptor(const _HydrationComponent());
    registry.registerDescriptor(const _WaterDropGaugeComponent());
    registry.registerDescriptor(const _HabitProgressRingComponent());
    registry.registerDescriptor(const _GoalRingComponent());
    registry.registerDescriptor(const _HealthTrendComponent());
    registry.registerDescriptor(const _WeekBarsComponent());
    registry.registerDescriptor(const _TrendBarComponent());
    registry.registerDescriptor(const _SleepChartComponent());
    registry.registerDescriptor(const _WeightTrendComponent());
    registry.registerDescriptor(const _SleepSummaryComponent());
  }
  if (registerMealKit) {
    registry.registerDescriptor(const _MealNutritionComponent());
    registry.registerDescriptor(const _MealMacroComponent());
    registry.registerDescriptor(const _NutrientTargetComponent());
    registry.registerDescriptor(const _MealPlanSummaryComponent());
  }
  if (registerWorkoutKit) {
    registry.registerDescriptor(const _BodyMapComponent());
    registry.registerDescriptor(const _ExerciseLibraryComponent());
    registry.registerDescriptor(const _TrailPreviewComponent());
  }
  if (registerLabsKit) {
    registry.registerDescriptor(const _LabTrendComponent());
    registry.registerDescriptor(const _LabResultRowsComponent());
    registry.registerDescriptor(const _LabDocumentRowComponent());
    registry.registerDescriptor(const _LabTimelineComponent());
    registry.registerDescriptor(const _LabBiomarkerComponent());
    registry.registerDescriptor(const _LabComparisonComponent());
    registry.registerDescriptor(const _LabVitalTrendComponent());
  }
  if (registerMedsKit) {
    registry.registerDescriptor(const _BlisterStripComponent());
    registry.registerDescriptor(const _MedicineCardComponent());
    registry.registerDescriptor(const _TaperTimelineComponent());
    registry.registerDescriptor(const _DoseHistoryCalendarComponent());
  }
  if (registerCycleKit) {
    registry.registerDescriptor(const _CycleCalendarComponent());
    registry.registerDescriptor(const _CycleSymptomChipsComponent());
    registry.registerDescriptor(const _CycleFlowPickerComponent());
    registry.registerDescriptor(const _CyclePhaseCardsComponent());
  }
}

class _HeatmapComponent extends ComponentDescriptor<NoComponentConfig> {
  const _HeatmapComponent();

  @override
  ComponentId get id => recordHeatmapId;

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

class _WaterDropGaugeComponent extends ComponentDescriptor<NoComponentConfig> {
  const _WaterDropGaugeComponent();

  @override
  ComponentId get id => recordWaterDropGaugeId;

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

class _HabitProgressRingComponent
    extends ComponentDescriptor<NoComponentConfig> {
  const _HabitProgressRingComponent();

  @override
  ComponentId get id => recordHabitProgressRingId;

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
  ) => const HabitProgressRingSection();
}

class _BodyMapComponent extends ComponentDescriptor<NoComponentConfig> {
  const _BodyMapComponent();

  @override
  ComponentId get id => recordBodyMapId;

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
  ) => const BodyMapSection();
}

class _ExerciseLibraryComponent extends ComponentDescriptor<NoComponentConfig> {
  const _ExerciseLibraryComponent();

  @override
  ComponentId get id => recordExerciseLibraryId;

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
  ) => const ExerciseLibrarySection();
}

class _MealNutritionComponent extends ComponentDescriptor<NoComponentConfig> {
  const _MealNutritionComponent();

  @override
  ComponentId get id => recordMealNutritionId;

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
  ) => const MealNutritionCardSection();
}

class _HydrationComponent extends ComponentDescriptor<NoComponentConfig> {
  const _HydrationComponent();

  @override
  ComponentId get id => recordHydrationId;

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

class _GoalRingComponent extends ComponentDescriptor<NoComponentConfig> {
  const _GoalRingComponent();

  @override
  ComponentId get id => recordGoalRingId;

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
  ComponentId get id => recordHealthTrendId;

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
  ComponentId get id => recordWeekBarsId;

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
  ComponentId get id => recordTrendBarId;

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

class _MealMacroComponent extends ComponentDescriptor<NoComponentConfig> {
  const _MealMacroComponent();

  @override
  ComponentId get id => recordMealMacroId;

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
  ) => const MealMacroBreakdownSection();
}

class _NutrientTargetComponent extends ComponentDescriptor<NoComponentConfig> {
  const _NutrientTargetComponent();

  @override
  ComponentId get id => recordNutrientTargetId;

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
  ) => const MealNutrientTargetSection();
}

class _MealPlanSummaryComponent extends ComponentDescriptor<NoComponentConfig> {
  const _MealPlanSummaryComponent();

  @override
  ComponentId get id => recordMealPlanSummaryId;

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
  ) => const MealPlanSummarySection();
}

class _SleepChartComponent extends ComponentDescriptor<NoComponentConfig> {
  const _SleepChartComponent();

  @override
  ComponentId get id => recordSleepChartId;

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
  ComponentId get id => recordWeightTrendId;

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
  ComponentId get id => recordSleepSummaryId;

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

class _LabTrendComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabTrendComponent();

  @override
  ComponentId get id => recordLabTrendId;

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
  ) => const LabTrendSection();
}

class _LabResultRowsComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabResultRowsComponent();

  @override
  ComponentId get id => recordLabResultRowsId;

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
  ) => const LabResultRowsSection();
}

class _LabDocumentRowComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabDocumentRowComponent();

  @override
  ComponentId get id => recordLabDocumentRowId;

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
  ) => const LabDocumentRowSection();
}

class _LabTimelineComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabTimelineComponent();

  @override
  ComponentId get id => recordLabTimelineId;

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
  ) => const LabTimelineSection();
}

class _LabBiomarkerComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabBiomarkerComponent();

  @override
  ComponentId get id => recordLabBiomarkerId;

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
  ) => const LabBiomarkerSection();
}

class _LabComparisonComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabComparisonComponent();

  @override
  ComponentId get id => recordLabComparisonId;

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
  ) => const LabComparisonSection();
}

class _LabVitalTrendComponent extends ComponentDescriptor<NoComponentConfig> {
  const _LabVitalTrendComponent();

  @override
  ComponentId get id => recordLabVitalTrendId;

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
  ) => const LabVitalTrendSection();
}

class _BlisterStripComponent extends ComponentDescriptor<NoComponentConfig> {
  const _BlisterStripComponent();

  @override
  ComponentId get id => recordBlisterStripId;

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
  ) => const BlisterStripSection();
}

class _MedicineCardComponent extends ComponentDescriptor<NoComponentConfig> {
  const _MedicineCardComponent();

  @override
  ComponentId get id => recordDrugStockCardId;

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
  ) => const MedicineCardSection();
}

class _TaperTimelineComponent extends ComponentDescriptor<NoComponentConfig> {
  const _TaperTimelineComponent();

  @override
  ComponentId get id => recordTaperTimelineId;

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
  ) => const TaperTimelineSection();
}

class _DoseHistoryCalendarComponent
    extends ComponentDescriptor<NoComponentConfig> {
  const _DoseHistoryCalendarComponent();

  @override
  ComponentId get id => recordDoseHistoryCalendarId;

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
  ) => const DoseHistoryCalendarSection();
}

class _CycleCalendarComponent extends ComponentDescriptor<NoComponentConfig> {
  const _CycleCalendarComponent();

  @override
  ComponentId get id => recordCycleCalendarId;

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
  ) => const CycleCalendarSection();
}

class _CycleSymptomChipsComponent
    extends ComponentDescriptor<NoComponentConfig> {
  const _CycleSymptomChipsComponent();

  @override
  ComponentId get id => recordCycleSymptomChipsId;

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
  ) => const CycleSymptomChipsSection();
}

class _CycleFlowPickerComponent extends ComponentDescriptor<NoComponentConfig> {
  const _CycleFlowPickerComponent();

  @override
  ComponentId get id => recordCycleFlowPickerId;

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
  ) => const CycleFlowPickerSection();
}

class _CyclePhaseCardsComponent extends ComponentDescriptor<NoComponentConfig> {
  const _CyclePhaseCardsComponent();

  @override
  ComponentId get id => recordCyclePhaseCardsId;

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
  ) => const CyclePhaseCardsSection();
}

class _TrailPreviewComponent extends ComponentDescriptor<NoComponentConfig> {
  const _TrailPreviewComponent();

  @override
  ComponentId get id => recordTrailPreviewId;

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
  ) => const WorkoutRouteSection();
}

class _MeasurementProgressComponent
    extends ComponentDescriptor<NoComponentConfig> {
  const _MeasurementProgressComponent();

  @override
  ComponentId get id => recordMeasurementProgressId;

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
  ) => const WorkoutProgressSection();
}

class _FilterPanelComponent extends ComponentDescriptor<NoComponentConfig> {
  const _FilterPanelComponent();

  @override
  ComponentId get id => recordFilterPanelId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {ComponentSize.compact};

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    if (MediaQuery.sizeOf(context).width < Breakpoints.desktop) {
      return const SizedBox.shrink();
    }
    return const RecordFilterPanelSection();
  }
}

class _CalendarComponent extends ComponentDescriptor<NoComponentConfig> {
  const _CalendarComponent();

  @override
  ComponentId get id => recordCalendarId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {ComponentSize.compact};

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    // 手机端不渲染：桌面才是这个面板的归属形态。
    if (MediaQuery.sizeOf(context).width < Breakpoints.desktop) {
      return const SizedBox.shrink();
    }
    return const RecordCalendarSection();
  }
}

class _NewEntryComponent extends ComponentDescriptor<NoComponentConfig> {
  const _NewEntryComponent();

  @override
  ComponentId get id => recordNewEntryId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {ComponentSize.compact};

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    if (MediaQuery.sizeOf(context).width < Breakpoints.desktop) {
      return const SizedBox.shrink();
    }
    return const RecordNewEntrySection();
  }
}

class _DateComponent extends ComponentDescriptor<NoComponentConfig> {
  const _DateComponent();

  @override
  ComponentId get id => recordDateId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    // 默认布局要 `compact`（与日历 / 快速录入并排）。不覆写会落到基类的
    // `{regular}`，而 `regular` 在双列桌面网格里跨满整行。
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const RecordDateSection();
  }
}

class _QuickEntryComponent extends ComponentDescriptor<NoComponentConfig> {
  const _QuickEntryComponent();

  @override
  ComponentId get id => recordQuickEntryId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    // 默认布局要 `compact`。不覆写会落到基类的 `{regular}`，
    // 在双列桌面网格里跨满整行。
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const RecordQuickActionSection();
  }
}

class _MiniTrendComponent extends ComponentDescriptor<NoComponentConfig> {
  const _MiniTrendComponent();

  @override
  ComponentId get id => recordMiniTrendId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const MiniTrendPanel();
  }
}

class _FilterComponent extends ComponentDescriptor<NoComponentConfig> {
  const _FilterComponent();

  @override
  ComponentId get id => recordFilterId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    // 默认布局要 `compact`；不覆写会落到基类的 `{regular}`，桌面下占满整行。
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const RecordFilterSection();
  }
}

class _TimelineComponent extends ComponentDescriptor<NoComponentConfig> {
  const _TimelineComponent();

  @override
  ComponentId get id => recordTimelineId;

  @override
  NoComponentConfig get defaultConfig => const NoComponentConfig();

  @override
  Set<ComponentSize> get supportedSizes => {
    // 默认布局要 `wide`（时间线独占一行）。`regular` 在双列下同样跨满两列，
    // 观感恰好一致——但那是巧合而不是声明，换到三列或改 `regular` 的语义就会
    // 错位。声明成它实际想要的东西。
    ComponentSize.compact,
    ComponentSize.regular,
    ComponentSize.wide,
  };

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
    ComponentRenderContext render,
    NoComponentConfig config,
  ) {
    return const RecordTimelineSection();
  }
}
