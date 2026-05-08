// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealPlan _$MealPlanFromJson(Map<String, dynamic> json) => _MealPlan(
  id: (json['id'] as num).toInt(),
  weekStartDate: json['week_start_date'] as String,
  shareToken: json['share_token'] as String?,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => MealPlanItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$MealPlanToJson(_MealPlan instance) => <String, dynamic>{
  'id': instance.id,
  'week_start_date': instance.weekStartDate,
  'share_token': instance.shareToken,
  'items': instance.items,
};

_MealPlanItem _$MealPlanItemFromJson(Map<String, dynamic> json) =>
    _MealPlanItem(
      id: (json['id'] as num).toInt(),
      recipe: (json['recipe'] as num).toInt(),
      recipeDetail: json['recipe_detail'] == null
          ? null
          : Recipe.fromJson(json['recipe_detail'] as Map<String, dynamic>),
      dayOfWeek: (json['day_of_week'] as num).toInt(),
      mealType: json['meal_type'] as String,
    );

Map<String, dynamic> _$MealPlanItemToJson(_MealPlanItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'recipe': instance.recipe,
      'recipe_detail': instance.recipeDetail,
      'day_of_week': instance.dayOfWeek,
      'meal_type': instance.mealType,
    };
