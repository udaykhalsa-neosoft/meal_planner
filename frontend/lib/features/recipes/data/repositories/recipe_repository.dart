import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/error/failures.dart';
import '../models/recipe.dart';

class RecipeRepository {
  final DioClient _dioClient = DioClient();

  Future<List<Recipe>> getRecipes({
    String? query,
    String? tags,
    String? sort,
  }) async {
    try {
      final response = await _dioClient.dio.get(
        'recipes/',
        queryParameters: {
          if (query != null && query.isNotEmpty) 'q': query,
          if (tags != null && tags.isNotEmpty) 'tags': tags,
          if (sort != null && sort.isNotEmpty) 'sort': sort,
        },
      );
      final data = response.data['data'] as List;
      return data.map((e) => Recipe.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to fetch recipes');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// KPI 8: Create a new recipe
  Future<Recipe> createRecipe(Map<String, dynamic> payload) async {
    try {
      final response = await _dioClient.dio.post('recipes/', data: payload);
      return Recipe.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to create recipe');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// KPI 10: Update a recipe
  Future<Recipe> updateRecipe(int id, Map<String, dynamic> payload) async {
    try {
      final response = await _dioClient.dio.put('recipes/$id/', data: payload);
      return Recipe.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to update recipe');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// KPI 10: Delete a recipe
  Future<void> deleteRecipe(int id) async {
    try {
      await _dioClient.dio.delete('recipes/$id/');
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to delete recipe');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// Get all available tags
  Future<List<RecipeTag>> getTags() async {
    try {
      final response = await _dioClient.dio.get('recipes/tags/');
      final data = response.data['data'] as List;
      return data.map((e) => RecipeTag.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to fetch tags');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// Get ingredient suggestions from common system items
  Future<List<Map<String, dynamic>>> getIngredientSuggestions() async {
    try {
      final response = await _dioClient.dio.get(
        'recipes/ingredients/suggestions/',
      );
      final data = response.data['data'] as List;
      return data.map((e) => e as Map<String, dynamic>).toList();
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to fetch suggestions');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// Get a shared recipe (public, no auth)
  Future<Recipe> getSharedRecipe(String uuid) async {
    try {
      final response = await _dioClient.dio.get('recipes/share/$uuid/');
      return Recipe.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Shared recipe not found');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }
}
