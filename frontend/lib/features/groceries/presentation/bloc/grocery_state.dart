import 'package:equatable/equatable.dart';
import '../../data/repositories/grocery_repository.dart';

abstract class GroceryState extends Equatable {
  const GroceryState();
  @override
  List<Object?> get props => [];
}

class GroceryInitial extends GroceryState {}

class GroceryLoading extends GroceryState {}

class GroceryLoaded extends GroceryState {
  final GroceryListData groceryList;
  const GroceryLoaded(this.groceryList);
  @override
  List<Object?> get props => [groceryList];
}

class GroceryEmpty extends GroceryState {
  final String weekStartDate;
  const GroceryEmpty(this.weekStartDate);
  @override
  List<Object?> get props => [weekStartDate];
}

class GroceryError extends GroceryState {
  final String message;
  const GroceryError(this.message);
  @override
  List<Object?> get props => [message];
}

class GroceryItemUpdating extends GroceryLoaded {
  final int updatingItemId;
  const GroceryItemUpdating(super.groceryList, this.updatingItemId);
  @override
  List<Object?> get props => [groceryList, updatingItemId];
}
