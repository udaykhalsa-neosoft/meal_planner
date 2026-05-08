import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/recipe_repository.dart';
import '../../../../core/error/failures.dart';
import 'recipe_event.dart';
import 'recipe_state.dart';

class RecipeBloc extends Bloc<RecipeEvent, RecipeState> {
  final RecipeRepository _repository;
  String? _currentQuery;
  String? _currentTags;
  String? _currentSort;

  RecipeBloc(this._repository) : super(RecipeInitial()) {
    on<LoadRecipesRequested>(_onLoadRecipes);
    on<CreateRecipeRequested>(_onCreateRecipe);
    on<UpdateRecipeRequested>(_onUpdateRecipe);
    on<DeleteRecipeRequested>(_onDeleteRecipe);
  }

  Future<void> _onLoadRecipes(
    LoadRecipesRequested event,
    Emitter<RecipeState> emit,
  ) async {
    emit(RecipeLoading());
    _currentQuery = event.query;
    _currentTags = event.tags;
    _currentSort = event.sort;

    try {
      final recipes = await _repository.getRecipes(
        query: _currentQuery,
        tags: _currentTags,
        sort: _currentSort,
      );
      if (isClosed) return;
      emit(RecipeLoaded(recipes));
    } on ServerFailure catch (e) {
      emit(RecipeError(e.message));
    }
  }

  Future<void> _onCreateRecipe(
    CreateRecipeRequested event,
    Emitter<RecipeState> emit,
  ) async {
    final current = state;
    try {
      await _repository.createRecipe(event.payload);
      if (isClosed) return;
      emit(RecipeActionSuccess('Recipe created!'));
      add(
        LoadRecipesRequested(
          query: _currentQuery,
          tags: _currentTags,
          sort: _currentSort,
        ),
      );
    } on ServerFailure catch (e) {
      emit(RecipeError(e.message));
      if (current is RecipeLoaded) emit(current);
    }
  }

  Future<void> _onUpdateRecipe(
    UpdateRecipeRequested event,
    Emitter<RecipeState> emit,
  ) async {
    final current = state;
    try {
      await _repository.updateRecipe(event.id, event.payload);
      if (isClosed) return;
      emit(RecipeActionSuccess('Recipe updated!'));
      add(
        LoadRecipesRequested(
          query: _currentQuery,
          tags: _currentTags,
          sort: _currentSort,
        ),
      );
    } on ServerFailure catch (e) {
      emit(RecipeError(e.message));
      if (current is RecipeLoaded) emit(current);
    }
  }

  Future<void> _onDeleteRecipe(
    DeleteRecipeRequested event,
    Emitter<RecipeState> emit,
  ) async {
    final current = state;
    try {
      await _repository.deleteRecipe(event.id);
      if (isClosed) return;
      emit(RecipeActionSuccess('Recipe deleted!'));
      add(
        LoadRecipesRequested(
          query: _currentQuery,
          tags: _currentTags,
          sort: _currentSort,
        ),
      );
    } on ServerFailure catch (e) {
      emit(RecipeError(e.message));
      if (current is RecipeLoaded) emit(current);
    }
  }
}
