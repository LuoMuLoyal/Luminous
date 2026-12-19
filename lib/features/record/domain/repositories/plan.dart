import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/record/domain/entities/extensions/meal_plan.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Domain boundary for Lucent meal plans (`/api/v1/plans`).
abstract interface class PlanRepository {
  TaskEither<LucentFailure, MealPlanListData> listPlans({
    bool? active,
    int? limit,
  });

  TaskEither<LucentFailure, MealPlan> createPlan(CreateMealPlanInput input);

  TaskEither<LucentFailure, MealPlan> getPlan(String id);

  TaskEither<LucentFailure, MealPlan> updatePlan(
    String id,
    UpdateMealPlanInput input,
  );

  TaskEither<LucentFailure, void> deletePlan(String id);
}
