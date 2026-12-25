/// A lightweight meal-plan summary returned by Lucent `plan`.
class MealPlan {
  const MealPlan({
    required this.id,
    required this.title,
    required this.calories,
    required this.days,
    required this.mealsPerDay,
    required this.active,
    required this.day,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    this.goal,
    this.subtitle,
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.difficulty,
  });

  final String id;
  final String title;
  final String? goal;
  final String? subtitle;
  final int calories;
  final int days;
  final int mealsPerDay;
  final int? proteinG;
  final int? carbsG;
  final int? fatG;
  final List<String> tags;
  final String? difficulty;
  final bool active;
  final int day;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Page of meal plans returned by `GET /plans`.
class MealPlanListData {
  const MealPlanListData({required this.items, required this.total});

  final List<MealPlan> items;
  final int total;
}

/// Input for `POST /plans`.
class CreateMealPlanInput {
  const CreateMealPlanInput({
    required this.title,
    required this.calories,
    required this.days,
    required this.mealsPerDay,
    this.goal,
    this.subtitle,
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.tags,
    this.difficulty,
    this.active,
    this.day,
  });

  final String title;
  final String? goal;
  final String? subtitle;
  final int calories;
  final int days;
  final int mealsPerDay;
  final int? proteinG;
  final int? carbsG;
  final int? fatG;
  final List<String>? tags;
  final String? difficulty;
  final bool? active;
  final int? day;
}

/// Full replacement payload for `PATCH /plans/:id`.
///
/// Nullable fields are sent explicitly (including `null`) so clearing an
/// optional field in the editor actually clears it.
class UpdateMealPlanInput {
  const UpdateMealPlanInput({
    required this.title,
    required this.calories,
    required this.days,
    required this.mealsPerDay,
    required this.active,
    required this.day,
    this.goal,
    this.subtitle,
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.tags = const <String>[],
    this.difficulty,
  });

  final String title;
  final String? goal;
  final String? subtitle;
  final int calories;
  final int days;
  final int mealsPerDay;
  final int? proteinG;
  final int? carbsG;
  final int? fatG;
  final List<String> tags;
  final String? difficulty;
  final bool active;
  final int day;
}
