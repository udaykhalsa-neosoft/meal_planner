import 'package:equatable/equatable.dart';

abstract class GroceryEvent extends Equatable {
  const GroceryEvent();
  @override
  List<Object?> get props => [];
}

class GenerateGroceryListRequested extends GroceryEvent {
  final String weekStartDate;
  final String? planId;
  const GenerateGroceryListRequested(this.weekStartDate, {this.planId});
  @override
  List<Object?> get props => [weekStartDate, planId];
}

class FetchGroceryListRequested extends GroceryEvent {
  final String weekStartDate;
  const FetchGroceryListRequested(this.weekStartDate);
  @override
  List<Object?> get props => [weekStartDate];
}

/// KPI 18: Toggle item purchased
class ToggleItemPurchased extends GroceryEvent {
  final int itemId;
  final bool isPurchased;
  const ToggleItemPurchased(this.itemId, this.isPurchased);
  @override
  List<Object?> get props => [itemId, isPurchased];
}

/// KPI 16: Update item quantity
class UpdateItemQuantity extends GroceryEvent {
  final int itemId;
  final double quantity;
  const UpdateItemQuantity(this.itemId, this.quantity);
  @override
  List<Object?> get props => [itemId, quantity];
}

/// KPI 17: Add custom item
class AddCustomItemRequested extends GroceryEvent {
  final int groceryListId;
  final String name;
  final double quantity;
  final String unit;
  final String category;
  const AddCustomItemRequested({
    required this.groceryListId,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.category,
  });
  @override
  List<Object?> get props => [groceryListId, name, quantity, unit, category];
}

class DeleteItemRequested extends GroceryEvent {
  final int itemId;
  const DeleteItemRequested(this.itemId);
  @override
  List<Object?> get props => [itemId];
}
