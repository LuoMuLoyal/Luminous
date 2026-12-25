import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/plan/presentation/widgets/plan_summary_section.dart';

/// `meal.plan_summary` 组件 id。record 表面仍把它列在 owned 里。
const mealPlanSummaryId = ComponentId('meal.plan_summary');

/// 把 plan 的组件注册进 [registry]。
///
/// [registerMealKit] 对应官方内置导入组件包 `luminous.meal-kit`。
/// 为 false 时跳过对应描述符，布局里仍引用它们的条目会按未知 id 降级跳过。
void registerPlanComponents(
  ComponentRegistry registry, {
  bool registerMealKit = true,
}) {
  if (!registerMealKit) return;
  registry.registerDescriptor(const _MealPlanSummaryComponent());
}

class _MealPlanSummaryComponent extends ComponentDescriptor<NoComponentConfig> {
  const _MealPlanSummaryComponent();

  @override
  ComponentId get id => mealPlanSummaryId;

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
