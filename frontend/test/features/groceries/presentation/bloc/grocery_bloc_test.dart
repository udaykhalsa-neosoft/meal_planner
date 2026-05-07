import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/groceries/data/repositories/grocery_repository.dart';
import 'package:frontend/features/groceries/presentation/bloc/grocery_bloc.dart';
import 'package:frontend/features/groceries/presentation/bloc/grocery_event.dart';
import 'package:frontend/features/groceries/presentation/bloc/grocery_state.dart';

import '../../../../mocks/mocks.dart';

void main() {
  late GroceryBloc groceryBloc;
  late MockGroceryRepository mockGroceryRepository;

  setUp(() {
    mockGroceryRepository = MockGroceryRepository();
    groceryBloc = GroceryBloc(mockGroceryRepository);
  });

  tearDown(() {
    groceryBloc.close();
  });

  group('GroceryBloc - KPI Validation', () {
    const tWeekStart = '2026-05-04';
    final tGroceryItem = GroceryItemData(
      id: 1,
      groceryListId: 10,
      name: 'Tomato',
      quantity: 5.0,
      unit: 'pcs',
      category: 'Produce',
      isPurchased: false,
    );
    final tGroceryList = GroceryListData(
      id: 10,
      weekStartDate: tWeekStart,
      items: [tGroceryItem],
    );

    test('initial state should be GroceryInitial', () {
      expect(groceryBloc.state, equals(GroceryInitial()));
    });

    blocTest<GroceryBloc, GroceryState>(
      'emits [GroceryLoading, GroceryLoaded] when generation is successful (KPI 14/15)',
      build: () {
        when(() => mockGroceryRepository.generateGroceryList(
              weekStartDate: any(named: 'weekStartDate'),
              mealPlanId: any(named: 'mealPlanId'),
            )).thenAnswer((_) async => tGroceryList);
        return groceryBloc;
      },
      act: (bloc) => bloc.add(const GenerateGroceryListRequested(tWeekStart)),
      expect: () => [
        GroceryLoading(),
        GroceryLoaded(tGroceryList),
      ],
    );

    blocTest<GroceryBloc, GroceryState>(
      'emits [GroceryLoaded] with optimistic update for ToggleItemPurchased (KPI 18)',
      build: () {
        when(() => mockGroceryRepository.togglePurchased(any(), any()))
            .thenAnswer((_) async => tGroceryItem);
        return groceryBloc;
      },
      seed: () => GroceryLoaded(tGroceryList),
      act: (bloc) => bloc.add(const ToggleItemPurchased(1, true)),
      expect: () => [
        GroceryLoaded(GroceryListData(
          id: 10,
          weekStartDate: tWeekStart,
          items: [
            GroceryItemData(
              id: 1,
              groceryListId: 10,
              name: 'Tomato',
              quantity: 5.0,
              unit: 'pcs',
              category: 'Produce',
              isPurchased: true,
            )
          ],
        )),
      ],
      verify: (_) {
        verify(() => mockGroceryRepository.togglePurchased(1, true)).called(1);
      },
    );
  });
}
