import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/workout/presentation/widgets/body_map_section.dart';
import 'package:luminous/features/workout/presentation/widgets/exercise_library.dart';
import 'package:luminous/features/workout/presentation/widgets/workout_progress_section.dart';
import 'package:luminous/features/workout/presentation/widgets/workout_route_section.dart';

/// workout 组件 id。record 表面仍把这些 id 列在 owned 里。
const workoutBodyMapId = ComponentId('body.anatomy_map');
const workoutExerciseLibraryId = ComponentId('workout.exercise_library');
const workoutTrailPreviewId = ComponentId('workout.route_preview');
const workoutMeasurementProgressId = ComponentId('trend.measurement_progress');

/// 把 workout 的组件注册进 [registry]。
///
/// [registerWorkoutKit] 对应官方内置导入组件包 `luminous.workout-kit`。
/// [registerHealthKit] 对应 `luminous.health-kit`，控制
/// `trend.measurement_progress`。为 false 时跳过对应描述符，布局里仍引用
/// 它们的条目会按未知 id 降级跳过。
void registerWorkoutComponents(
  ComponentRegistry registry, {
  bool registerWorkoutKit = true,
  bool registerHealthKit = true,
}) {
  if (registerHealthKit) {
    registry.registerDescriptor(const _MeasurementProgressComponent());
  }
  if (registerWorkoutKit) {
    registry.registerDescriptor(const _BodyMapComponent());
    registry.registerDescriptor(const _ExerciseLibraryComponent());
    registry.registerDescriptor(const _TrailPreviewComponent());
  }
}

class _BodyMapComponent extends ComponentDescriptor<NoComponentConfig> {
  const _BodyMapComponent();

  @override
  ComponentId get id => workoutBodyMapId;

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
  ComponentId get id => workoutExerciseLibraryId;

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

class _TrailPreviewComponent extends ComponentDescriptor<NoComponentConfig> {
  const _TrailPreviewComponent();

  @override
  ComponentId get id => workoutTrailPreviewId;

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
  ComponentId get id => workoutMeasurementProgressId;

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
