import 'package:luminous/core/providers/instrumentation/data_change_bus.dart';
import 'package:luminous/features/record/domain/entities/extensions/meal_plan.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'plan.g.dart';

/// Active meal plan for the `meal.plan_summary` component.
///
/// Returns `null` when no plan is active so the component can stay hidden
/// instead of inventing a placeholder plan.
@riverpod
Future<MealPlan?> activeMealPlan(Ref ref) async {
  ref.watch(dataChangeVersionProvider(DataChangeTopic.currentMedicines));
  final result = await ref
      .watch(planRepositoryProvider)
      .listPlans(active: true, limit: 1)
      .run();
  return result.fold((failure) => throw failure, (data) {
    return data.items.isEmpty ? null : data.items.first;
  });
}
