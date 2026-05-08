import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/grocery_repository.dart';
import '../../../../core/error/failures.dart';
import 'grocery_event.dart';
import 'grocery_state.dart';

class GroceryBloc extends Bloc<GroceryEvent, GroceryState> {
  final GroceryRepository _repository;

  GroceryBloc(this._repository) : super(GroceryInitial()) {
    on<GenerateGroceryListRequested>(_onGenerateRequested);
    on<FetchGroceryListRequested>(_onFetchRequested);
    on<ToggleItemPurchased>(_onTogglePurchased);
    on<UpdateItemQuantity>(_onUpdateQuantity);
    on<AddCustomItemRequested>(_onAddCustomItem);
    on<DeleteItemRequested>(_onDeleteItem);
  }

  Future<void> _onGenerateRequested(
    GenerateGroceryListRequested event,
    Emitter<GroceryState> emit,
  ) async {
    emit(GroceryLoading());
    try {
      final groceryList = await _repository.generateGroceryList(
        weekStartDate: event.weekStartDate,
        mealPlanId: event.planId,
      );
      emit(GroceryLoaded(groceryList));
    } on ServerFailure catch (e) {
      emit(GroceryError(e.message));
    }
  }

  Future<void> _onFetchRequested(
    FetchGroceryListRequested event,
    Emitter<GroceryState> emit,
  ) async {
    emit(GroceryLoading());
    try {
      final groceryList = await _repository.fetchGroceryList(
        event.weekStartDate,
      );
      if (groceryList == null) {
        emit(GroceryEmpty(event.weekStartDate));
      } else {
        emit(GroceryLoaded(groceryList));
      }
    } on ServerFailure catch (e) {
      emit(GroceryError(e.message));
    }
  }

  /// KPI 18: Toggle purchased with optimistic UI update
  Future<void> _onTogglePurchased(
    ToggleItemPurchased event,
    Emitter<GroceryState> emit,
  ) async {
    final current = state;
    if (current is! GroceryLoaded) return;

    // Optimistic update — flip locally immediately
    final updatedItems = current.groceryList.items.map((item) {
      if (item.id == event.itemId) {
        return GroceryItemData(
          id: item.id,
          groceryListId: item.groceryListId,
          name: item.name,
          quantity: item.quantity,
          unit: item.unit,
          category: item.category,
          isPurchased: event.isPurchased,
        );
      }
      return item;
    }).toList();

    final optimisticList = GroceryListData(
      id: current.groceryList.id,
      weekStartDate: current.groceryList.weekStartDate,
      items: updatedItems,
    );
    emit(GroceryLoaded(optimisticList));

    try {
      await _repository.togglePurchased(event.itemId, event.isPurchased);
    } on ServerFailure catch (e) {
      // Revert on failure
      emit(GroceryLoaded(current.groceryList));
      emit(GroceryError(e.message));
    }
  }

  /// KPI 16: Update quantity
  Future<void> _onUpdateQuantity(
    UpdateItemQuantity event,
    Emitter<GroceryState> emit,
  ) async {
    final current = state;
    if (current is! GroceryLoaded) return;

    emit(GroceryItemUpdating(current.groceryList, event.itemId));
    try {
      final updated = await _repository.updateItem(
        event.itemId,
        quantity: event.quantity,
      );
      final updatedItems = current.groceryList.items.map((item) {
        if (item.id == event.itemId) return updated;
        return item;
      }).toList();
      final updatedList = GroceryListData(
        id: current.groceryList.id,
        weekStartDate: current.groceryList.weekStartDate,
        items: updatedItems,
      );
      emit(GroceryLoaded(updatedList));
    } on ServerFailure catch (e) {
      emit(GroceryLoaded(current.groceryList));
      emit(GroceryError(e.message));
    }
  }

  /// KPI 17: Add custom item
  Future<void> _onAddCustomItem(
    AddCustomItemRequested event,
    Emitter<GroceryState> emit,
  ) async {
    final current = state;
    if (current is! GroceryLoaded) return;

    try {
      final newItem = await _repository.addCustomItem(
        groceryListId: event.groceryListId,
        name: event.name,
        quantity: event.quantity,
        unit: event.unit,
        category: event.category,
      );
      final updatedItems = [...current.groceryList.items, newItem];
      final updatedList = GroceryListData(
        id: current.groceryList.id,
        weekStartDate: current.groceryList.weekStartDate,
        items: updatedItems,
      );
      emit(GroceryLoaded(updatedList));
    } on ServerFailure catch (e) {
      emit(GroceryLoaded(current.groceryList));
      emit(GroceryError(e.message));
    }
  }

  Future<void> _onDeleteItem(
    DeleteItemRequested event,
    Emitter<GroceryState> emit,
  ) async {
    final current = state;
    if (current is! GroceryLoaded) return;

    final updatedItems = current.groceryList.items
        .where((i) => i.id != event.itemId)
        .toList();
    final updatedList = GroceryListData(
      id: current.groceryList.id,
      weekStartDate: current.groceryList.weekStartDate,
      items: updatedItems,
    );
    emit(GroceryLoaded(updatedList));

    try {
      await _repository.deleteItem(event.itemId);
    } on ServerFailure catch (_) {
      emit(GroceryLoaded(current.groceryList));
    }
  }
}
