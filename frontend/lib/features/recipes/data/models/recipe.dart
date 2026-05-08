import 'package:freezed_annotation/freezed_annotation.dart';

part 'recipe.freezed.dart';
part 'recipe.g.dart';

@freezed
abstract class Recipe with _$Recipe {
  const factory Recipe({
    required int id,
    required String name,
    required String instructions,
    @JsonKey(name: 'prep_time_minutes') required int prepTimeMinutes,
    required int calories,
    @JsonKey(name: 'protein_g') required double proteinG,
    @JsonKey(name: 'carbs_g') required double carbsG,
    @JsonKey(name: 'fat_g') required double fatG,
    @JsonKey(name: 'is_public') required bool isPublic,
    @Default([]) List<RecipeIngredient> ingredients,
    @Default([]) List<RecipeTag> tags,
    @JsonKey(name: 'share_token') String? shareToken,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _Recipe;

  factory Recipe.fromJson(Map<String, dynamic> json) => _$RecipeFromJson(json);
}

@freezed
abstract class RecipeIngredient with _$RecipeIngredient {
  const factory RecipeIngredient({
    required int id,
    required String name,
    required double quantity,
    required String unit,
    required String category,
  }) = _RecipeIngredient;

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) =>
      _$RecipeIngredientFromJson(json);
}

@freezed
abstract class RecipeTag with _$RecipeTag {
  const factory RecipeTag({required int id, required String name}) = _RecipeTag;

  factory RecipeTag.fromJson(Map<String, dynamic> json) =>
      _$RecipeTagFromJson(json);
}
