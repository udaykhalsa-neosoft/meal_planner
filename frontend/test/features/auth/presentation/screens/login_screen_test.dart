import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_event.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_state.dart';
import 'package:frontend/features/auth/presentation/screens/login_screen.dart';
import 'package:frontend/core/theme/glass_container.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late MockAuthBloc mockAuthBloc;

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    when(() => mockAuthBloc.state).thenReturn(AuthInitial());

    GoogleFonts.config.allowRuntimeFetching = true;
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: BlocProvider<AuthBloc>.value(
        value: mockAuthBloc,
        child: const LoginScreen(),
      ),
    );
  }

  group('LoginScreen Widget Tests', () {
    testWidgets('renders email and password fields', (tester) async {
      await tester.runAsync(() async {
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byType(TextField), findsNWidgets(2));
        expect(find.text('Email'), findsOneWidget);
        expect(find.text('Password'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
      });
    });

    testWidgets('renders GlassContainer (Glassmorphism Check)', (tester) async {
      await tester.runAsync(() async {
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(GlassContainer), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
      });
    });

    testWidgets('renders "Let\'s Eat 🚀" button in login mode', (tester) async {
      await tester.runAsync(() async {
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Let\'s Eat 🚀'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
      });
    });

    testWidgets('layout is constrained to 440px (KPI 27)', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;

      await tester.runAsync(() async {
        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pump(const Duration(milliseconds: 100));

        final constrainedBoxFinder = find.byWidgetPredicate(
          (widget) =>
              widget is ConstrainedBox && widget.constraints.maxWidth == 440,
        );

        expect(constrainedBoxFinder, findsAtLeastNWidgets(1));

        final constrainedBox = tester.widget<ConstrainedBox>(
          constrainedBoxFinder.first,
        );
        expect(constrainedBox.constraints.maxWidth, 440);

        await tester.pumpWidget(const SizedBox());
      });

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });
}
