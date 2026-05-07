import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/groceries/data/repositories/grocery_repository.dart';
import 'package:frontend/features/groceries/presentation/bloc/grocery_bloc.dart';
import 'package:frontend/features/groceries/presentation/bloc/grocery_event.dart';
import 'package:frontend/features/groceries/presentation/bloc/grocery_state.dart';
import 'package:frontend/features/groceries/presentation/screens/grocery_list_screen.dart';

class MockGroceryBloc extends MockBloc<GroceryEvent, GroceryState>
    implements GroceryBloc {}

void main() {
  late MockGroceryBloc mockGroceryBloc;

  setUp(() {
    mockGroceryBloc = MockGroceryBloc();
    registerFallbackValue(const ToggleItemPurchased(1, true));
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: BlocProvider<GroceryBloc>.value(
        value: mockGroceryBloc,
        child: const GroceryListScreen(),
      ),
    );
  }

  group('GroceryListScreen Widget Tests', () {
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

    testWidgets('tapping an item toggles its purchased state (KPI 18)',
        (tester) async {
      when(() => mockGroceryBloc.state).thenReturn(GroceryLoaded(tGroceryList));

      await tester.runAsync(() async {
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Tomato'), findsOneWidget);

        // Tap the item
        await tester.tap(find.text('Tomato'));
        await tester.pump();

        verify(() => mockGroceryBloc.add(const ToggleItemPurchased(1, true)))
            .called(1);
        
        await tester.pumpWidget(const SizedBox());
      });
    });
  });
}
