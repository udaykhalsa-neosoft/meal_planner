import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../features/recipes/data/models/recipe.dart';

part 'meal_plan.freezed.dart';
part 'meal_plan.g.dart';

@freezed
abstract class MealPlan with _$MealPlan {
  const factory MealPlan({
    required int id,
    @JsonKey(name: 'week_start_date') required String weekStartDate,
    @JsonKey(name: 'share_token') String? shareToken,
    @Default([]) List<MealPlanItem> items,
  }) = _MealPlan;

  factory MealPlan.fromJson(Map<String, dynamic> json) =>
      _$MealPlanFromJson(json);
}

@freezed
abstract class MealPlanItem with _$MealPlanItem {
  const factory MealPlanItem({
    required int id,
    required int recipe,
    @JsonKey(name: 'recipe_detail') Recipe? recipeDetail,
    @JsonKey(name: 'day_of_week') required int dayOfWeek,
    @JsonKey(name: 'meal_type') required String mealType,
  }) = _MealPlanItem;

  factory MealPlanItem.fromJson(Map<String, dynamic> json) =>
      _$MealPlanItemFromJson(json);
}
