import 'package:equatable/equatable.dart';

abstract class RecipeEvent extends Equatable {
  const RecipeEvent();
  @override
  List<Object?> get props => [];
}

class LoadRecipesRequested extends RecipeEvent {
  final String? query;
  final String? tags;
  final String? sort;
  const LoadRecipesRequested({this.query, this.tags, this.sort});
  @override
  List<Object?> get props => [query, tags, sort];
}

/// KPI 8: Create a recipe
class CreateRecipeRequested extends RecipeEvent {
  final Map<String, dynamic> payload;
  const CreateRecipeRequested(this.payload);
  @override
  List<Object?> get props => [payload];
}

/// KPI 10: Edit a recipe
class UpdateRecipeRequested extends RecipeEvent {
  final int id;
  final Map<String, dynamic> payload;
  const UpdateRecipeRequested(this.id, this.payload);
  @override
  List<Object?> get props => [id, payload];
}

/// KPI 10: Delete a recipe
class DeleteRecipeRequested extends RecipeEvent {
  final int id;
  const DeleteRecipeRequested(this.id);
  @override
  List<Object?> get props => [id];
}
