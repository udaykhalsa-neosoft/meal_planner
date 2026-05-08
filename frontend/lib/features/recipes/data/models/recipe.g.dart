// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Recipe _$RecipeFromJson(Map<String, dynamic> json) => _Recipe(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  instructions: json['instructions'] as String,
  prepTimeMinutes: (json['prep_time_minutes'] as num).toInt(),
  calories: (json['calories'] as num).toInt(),
  proteinG: (json['protein_g'] as num).toDouble(),
  carbsG: (json['carbs_g'] as num).toDouble(),
  fatG: (json['fat_g'] as num).toDouble(),
  isPublic: json['is_public'] as bool,
  ingredients:
      (json['ingredients'] as List<dynamic>?)
          ?.map((e) => RecipeIngredient.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  tags:
      (json['tags'] as List<dynamic>?)
          ?.map((e) => RecipeTag.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  shareToken: json['share_token'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$RecipeToJson(_Recipe instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'instructions': instance.instructions,
  'prep_time_minutes': instance.prepTimeMinutes,
  'calories': instance.calories,
  'protein_g': instance.proteinG,
  'carbs_g': instance.carbsG,
  'fat_g': instance.fatG,
  'is_public': instance.isPublic,
  'ingredients': instance.ingredients,
  'tags': instance.tags,
  'share_token': instance.shareToken,
  'created_at': instance.createdAt?.toIso8601String(),
};

_RecipeIngredient _$RecipeIngredientFromJson(Map<String, dynamic> json) =>
    _RecipeIngredient(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      category: json['category'] as String,
    );

Map<String, dynamic> _$RecipeIngredientToJson(_RecipeIngredient instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'quantity': instance.quantity,
      'unit': instance.unit,
      'category': instance.category,
    };

_RecipeTag _$RecipeTagFromJson(Map<String, dynamic> json) =>
    _RecipeTag(id: (json['id'] as num).toInt(), name: json['name'] as String);

Map<String, dynamic> _$RecipeTagToJson(_RecipeTag instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};
