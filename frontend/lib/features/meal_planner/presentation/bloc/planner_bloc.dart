import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/repositories/meal_plan_repository.dart';
import '../../data/models/meal_plan.dart';
import '../../../../core/error/failures.dart';

// ─── Events ────────────────────────────────────────────────
abstract class PlannerEvent extends Equatable {
  const PlannerEvent();
  @override
  List<Object?> get props => [];
}

class LoadPlanForWeek extends PlannerEvent {
  final String weekStartDate;
  const LoadPlanForWeek(this.weekStartDate);
  @override
  List<Object?> get props => [weekStartDate];
}

class LoadPlansRequested extends PlannerEvent {}

class NavigateWeek extends PlannerEvent {
  final int delta; // +1 forward, -1 backward
  const NavigateWeek(this.delta);
  @override
  List<Object?> get props => [delta];
}

class CopyWeekRequested extends PlannerEvent {
  final String sourceDate;
  final String targetDate;
  const CopyWeekRequested(this.sourceDate, this.targetDate);
  @override
  List<Object?> get props => [sourceDate, targetDate];
}

class AddMealItemRequested extends PlannerEvent {
  final int mealPlanId;
  final int recipeId;
  final int dayOfWeek;
  final String mealType;
  const AddMealItemRequested({
    required this.mealPlanId,
    required this.recipeId,
    required this.dayOfWeek,
    required this.mealType,
  });
  @override
  List<Object?> get props => [mealPlanId, recipeId, dayOfWeek, mealType];
}

class RemoveMealItemRequested extends PlannerEvent {
  final int itemId;
  final String weekStartDate;
  const RemoveMealItemRequested(this.itemId, this.weekStartDate);
  @override
  List<Object?> get props => [itemId, weekStartDate];
}

class LoadWeeklyNutrition extends PlannerEvent {
  final String weekStartDate;
  const LoadWeeklyNutrition(this.weekStartDate);
  @override
  List<Object?> get props => [weekStartDate];
}

class LogoutRequested extends PlannerEvent {}

// ─── States ────────────────────────────────────────────────
abstract class PlannerState extends Equatable {
  const PlannerState();
  @override
  List<Object?> get props => [];
}

class PlannerInitial extends PlannerState {}

class PlannerLoading extends PlannerState {}

class PlannerLoaded extends PlannerState {
  final MealPlan currentPlan;
  final String currentWeekDate;
  final List<MealPlan> allPlans;
  final Map<String, dynamic>? weeklyNutrition;

  const PlannerLoaded({
    required this.currentPlan,
    required this.currentWeekDate,
    required this.allPlans,
    this.weeklyNutrition,
  });

  @override
  List<Object?> get props => [
    currentPlan,
    currentWeekDate,
    allPlans,
    weeklyNutrition,
  ];
}

class PlannerError extends PlannerState {
  final String message;
  const PlannerError(this.message);
  @override
  List<Object?> get props => [message];
}

class PlannerActionSuccess extends PlannerState {
  final String message;
  const PlannerActionSuccess(this.message);
  @override
  List<Object?> get props => [message];
}

class PlannerLoggedOut extends PlannerState {}

// ─── BLoC ────────────────────────────────────────────────
class PlannerBloc extends Bloc<PlannerEvent, PlannerState> {
  final MealPlanRepository _repository;
  String _currentWeekDate = '';

  PlannerBloc(this._repository) : super(PlannerInitial()) {
    on<LoadPlanForWeek>(_onLoadPlanForWeek);
    on<LoadPlansRequested>(_onLoadPlansRequested);
    on<NavigateWeek>(_onNavigateWeek);
    on<CopyWeekRequested>(_onCopyWeekRequested);
    on<AddMealItemRequested>(_onAddMealItem);
    on<RemoveMealItemRequested>(_onRemoveMealItem);
    on<LoadWeeklyNutrition>(_onLoadWeeklyNutrition);
    on<LogoutRequested>(_onLogout);
  }

  String _getWeekStartDate([DateTime? date]) {
    final d = date ?? DateTime.now();
    final weekday = d.weekday; // Mon=1, Sun=7
    final monday = d.subtract(Duration(days: weekday - 1));
    return '${monday.year}-${monday.month.toString().padLeft(2, '0')}-${monday.day.toString().padLeft(2, '0')}';
  }

  String _offsetWeek(String dateStr, int weeks) {
    final parts = dateStr.split('-');
    final date = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    final newDate = date.add(Duration(days: 7 * weeks));
    return '${newDate.year}-${newDate.month.toString().padLeft(2, '0')}-${newDate.day.toString().padLeft(2, '0')}';
  }

  Future<void> _onLoadPlanForWeek(
    LoadPlanForWeek event,
    Emitter<PlannerState> emit,
  ) async {
    _currentWeekDate = event.weekStartDate;
    emit(PlannerLoading());
    try {
      final plan = await _repository.getOrCreatePlan(event.weekStartDate);
      final allPlans = await _repository.getMealPlans();
      if (isClosed) return;
      emit(
        PlannerLoaded(
          currentPlan: plan,
          currentWeekDate: event.weekStartDate,
          allPlans: allPlans,
        ),
      );
      // Fetch nutrition in background
      add(LoadWeeklyNutrition(event.weekStartDate));
    } on ServerFailure catch (e) {
      emit(PlannerError(e.message));
    }
  }

  Future<void> _onLoadPlansRequested(
    LoadPlansRequested event,
    Emitter<PlannerState> emit,
  ) async {
    final weekDate = _currentWeekDate.isEmpty
        ? _getWeekStartDate()
        : _currentWeekDate;
    add(LoadPlanForWeek(weekDate));
  }

  Future<void> _onNavigateWeek(
    NavigateWeek event,
    Emitter<PlannerState> emit,
  ) async {
    final currentWeek = _currentWeekDate.isEmpty
        ? _getWeekStartDate()
        : _currentWeekDate;
    final newWeek = _offsetWeek(currentWeek, event.delta);
    add(LoadPlanForWeek(newWeek));
  }

  Future<void> _onCopyWeekRequested(
    CopyWeekRequested event,
    Emitter<PlannerState> emit,
  ) async {
    try {
      await _repository.copyWeek(event.sourceDate, event.targetDate);
      if (isClosed) return;
      emit(const PlannerActionSuccess('Week copied successfully!'));
      // Reload to current target
      add(LoadPlanForWeek(event.targetDate));
    } on ServerFailure catch (e) {
      emit(PlannerError(e.message));
      add(LoadPlanForWeek(_currentWeekDate));
    }
  }

  Future<void> _onAddMealItem(
    AddMealItemRequested event,
    Emitter<PlannerState> emit,
  ) async {
    final currentState = state;
    if (currentState is! PlannerLoaded) return;

    try {
      await _repository.addItem(
        mealPlanId: event.mealPlanId,
        recipeId: event.recipeId,
        dayOfWeek: event.dayOfWeek,
        mealType: event.mealType,
      );

      // Fetch updated plan data silently
      final updatedPlan = await _repository.getOrCreatePlan(_currentWeekDate);
      final nutrition = await _repository.getWeeklyNutrition(_currentWeekDate);

      if (isClosed) return;
      emit(
        PlannerLoaded(
          currentPlan: updatedPlan,
          currentWeekDate: _currentWeekDate,
          allPlans: currentState.allPlans,
          weeklyNutrition: nutrition,
        ),
      );
    } on ServerFailure catch (e) {
      emit(PlannerError(e.message));
    }
  }

  Future<void> _onRemoveMealItem(
    RemoveMealItemRequested event,
    Emitter<PlannerState> emit,
  ) async {
    final currentState = state;
    if (currentState is! PlannerLoaded) return;

    try {
      await _repository.removeItem(event.itemId);

      // Fetch updated plan data silently
      final updatedPlan = await _repository.getOrCreatePlan(
        event.weekStartDate,
      );
      final nutrition = await _repository.getWeeklyNutrition(
        event.weekStartDate,
      );

      if (isClosed) return;
      emit(
        PlannerLoaded(
          currentPlan: updatedPlan,
          currentWeekDate: currentState.currentWeekDate,
          allPlans: currentState.allPlans,
          weeklyNutrition: nutrition,
        ),
      );
    } on ServerFailure catch (e) {
      emit(PlannerError(e.message));
    }
  }

  Future<void> _onLoadWeeklyNutrition(
    LoadWeeklyNutrition event,
    Emitter<PlannerState> emit,
  ) async {
    final current = state;
    if (current is! PlannerLoaded) return;
    try {
      final nutrition = await _repository.getWeeklyNutrition(
        event.weekStartDate,
      );
      if (isClosed) return;
      emit(
        PlannerLoaded(
          currentPlan: current.currentPlan,
          currentWeekDate: current.currentWeekDate,
          allPlans: current.allPlans,
          weeklyNutrition: nutrition,
        ),
      );
    } catch (_) {
      // Nutrition is optional — don't fail the whole state
    }
  }

  Future<void> _onLogout(
    LogoutRequested event,
    Emitter<PlannerState> emit,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    emit(PlannerLoggedOut());
  }
}
