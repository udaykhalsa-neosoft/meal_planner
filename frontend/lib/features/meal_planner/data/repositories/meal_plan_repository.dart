import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/error/failures.dart';
import '../models/meal_plan.dart';

class MealPlanRepository {
  final DioClient _dioClient = DioClient();

  Future<List<MealPlan>> getMealPlans() async {
    try {
      final response = await _dioClient.dio.get('mealplans/');
      final data = response.data['data'] as List;
      return data.map((e) => MealPlan.fromJson(e)).toList();
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to fetch meal plans');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// KPI 11: Get or create plan for a specific week
  Future<MealPlan> getOrCreatePlan(String weekStartDate) async {
    try {
      final response = await _dioClient.dio.post(
        'mealplans/',
        data: {'week_start_date': weekStartDate},
      );
      return MealPlan.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to create meal plan');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// Add a recipe to a meal plan slot
  Future<void> addItem({
    required int mealPlanId,
    required int recipeId,
    required int dayOfWeek,
    required String mealType,
  }) async {
    try {
      await _dioClient.dio.post(
        'mealplans/item/',
        data: {
          'meal_plan': mealPlanId,
          'recipe': recipeId,
          'day_of_week': dayOfWeek,
          'meal_type': mealType,
        },
      );
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to add meal');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// Remove an item from a meal plan
  Future<void> removeItem(int itemId) async {
    try {
      await _dioClient.dio.delete('mealplans/item/$itemId/');
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to remove meal');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// KPI 12: Copy a week's plan
  Future<MealPlan> copyWeek(String sourceDate, String targetDate) async {
    try {
      final response = await _dioClient.dio.post(
        'mealplans/copy/',
        data: {'source_week_date': sourceDate, 'target_week_date': targetDate},
      );
      return MealPlan.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to copy week');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// KPI 13: Get a shared plan (public, no auth)
  Future<MealPlan> getSharedPlan(String uuid) async {
    try {
      final response = await _dioClient.dio.get('mealplans/share/$uuid/');
      return MealPlan.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Shared plan not found');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// KPI 22: Get weekly nutrition report
  Future<Map<String, dynamic>> getWeeklyNutrition(String weekStartDate) async {
    try {
      final response = await _dioClient.dio.get(
        'mealplans/nutrition/weekly/',
        queryParameters: {'week_start_date': weekStartDate},
      );
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to fetch nutrition');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }
}
