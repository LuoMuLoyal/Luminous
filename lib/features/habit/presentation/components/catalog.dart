import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/habit/presentation/widgets/progress_ring_section.dart';

/// `habit.progress_ring` 组件 id。record 表面仍把它列在 owned 里。
const habitProgressRingId = ComponentId('habit.progress_ring');

/// 把 habit 的组件注册进 [registry]。
///
/// [registerHealthKit] 对应官方内置导入组件包 `luminous.health-kit`。
/// 为 false 时跳过对应描述符，布局里仍引用它们的条目会按未知 id 降级跳过。
void registerHabitComponents(
  ComponentRegistry registry, {
  bool registerHealthKit = true,
}) {
  if (!registerHealthKit) return;
  registry.registerDescriptor(const _HabitProgressRingComponent());
}

class _HabitProgressRingComponent
    extends ComponentDescriptor<NoComponentConfig> {
  const _HabitProgressRingComponent();

  @override
  ComponentId get id => habitProgressRingId;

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
