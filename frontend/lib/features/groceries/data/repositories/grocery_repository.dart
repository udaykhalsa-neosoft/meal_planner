import 'package:equatable/equatable.dart';
import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/error/failures.dart';

class GroceryListData extends Equatable {
  final int id;
  final String weekStartDate;
  final List<GroceryItemData> items;

  const GroceryListData({
    required this.id,
    required this.weekStartDate,
    required this.items,
  });

  factory GroceryListData.fromJson(Map<String, dynamic> json) {
    return GroceryListData(
      id: json['id'] ?? 0,
      weekStartDate: json['week_start_date'] ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => GroceryItemData.fromJson(e))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, weekStartDate, items];
}

class GroceryItemData extends Equatable {
  final int id;
  final int groceryListId;
  final String name;
  final double quantity;
  final String unit;
  final String category;
  final bool isPurchased;

  const GroceryItemData({
    required this.id,
    required this.groceryListId,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.category,
    required this.isPurchased,
  });

  factory GroceryItemData.fromJson(Map<String, dynamic> json) {
    return GroceryItemData(
      id: json['id'] ?? 0,
      groceryListId: json['grocery_list'] ?? 0,
      name: json['name'] ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] ?? '',
      category: json['category'] ?? '',
      isPurchased: json['is_purchased'] ?? false,
    );
  }

  @override
  List<Object?> get props => [
        id,
        groceryListId,
        name,
        quantity,
        unit,
        category,
        isPurchased,
      ];
}

class GroceryRepository {
  final DioClient _dioClient = DioClient();

  /// KPI 14 & 15: Generate grocery list from meal plan
  Future<GroceryListData> generateGroceryList({
    String? weekStartDate,
    String? mealPlanId,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (mealPlanId != null && mealPlanId.isNotEmpty) {
        body['meal_plan_id'] = int.parse(mealPlanId);
      }
      if (weekStartDate != null && weekStartDate.isNotEmpty) {
        body['week_start_date'] = weekStartDate;
      }

      final response = await _dioClient.dio.post(
        'grocery/generate/',
        data: body,
      );
      return GroceryListData.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw ServerFailure(
        e.error?.toString() ?? 'Failed to generate grocery list',
      );
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// KPI 19: Fetch existing grocery list (persists across sessions)
  Future<GroceryListData?> fetchGroceryList(String weekStartDate) async {
    try {
      final response = await _dioClient.dio.get(
        'grocery/',
        queryParameters: {'week_start_date': weekStartDate},
      );
      final data = response.data['data'] as List;
      if (data.isEmpty) return null;
      return GroceryListData.fromJson(data.first);
    } on DioException catch (e) {
      throw ServerFailure(
        e.error?.toString() ?? 'Failed to fetch grocery list',
      );
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// KPI 16: Update item quantity
  Future<GroceryItemData> updateItem(
    int itemId, {
    double? quantity,
    bool? isPurchased,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (quantity != null) body['quantity'] = quantity;
      if (isPurchased != null) body['is_purchased'] = isPurchased;

      final response = await _dioClient.dio.patch(
        'grocery/item/$itemId/',
        data: body,
      );
      return GroceryItemData.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to update item');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// KPI 17: Add custom item to grocery list
  Future<GroceryItemData> addCustomItem({
    required int groceryListId,
    required String name,
    required double quantity,
    required String unit,
    required String category,
  }) async {
    try {
      final response = await _dioClient.dio.post(
        'grocery/item/',
        data: {
          'grocery_list': groceryListId,
          'name': name,
          'quantity': quantity,
          'unit': unit,
          'category': category,
          'is_purchased': false,
        },
      );
      return GroceryItemData.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to add item');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  /// KPI 18: Toggle item purchased state
  Future<GroceryItemData> togglePurchased(int itemId, bool isPurchased) async {
    return updateItem(itemId, isPurchased: isPurchased);
  }

  /// Delete an item from grocery list
  Future<void> deleteItem(int itemId) async {
    try {
      await _dioClient.dio.delete('grocery/item/$itemId/');
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to delete item');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }
}
