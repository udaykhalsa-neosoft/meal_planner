import 'package:flutter/material.dart';
import 'package:frontend/features/auth/data/repositories/auth_repository.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/features/auth/presentation/screens/login_screen.dart';
import 'package:frontend/features/groceries/data/repositories/grocery_repository.dart';
import 'package:frontend/features/groceries/presentation/bloc/grocery_bloc.dart';
import 'package:frontend/features/groceries/presentation/screens/grocery_list_screen.dart';
import 'package:frontend/features/meal_planner/data/repositories/meal_plan_repository.dart';
import 'package:frontend/features/meal_planner/presentation/bloc/planner_bloc.dart';
import 'package:frontend/features/meal_planner/presentation/screens/planner_screen.dart';
import 'package:frontend/features/meal_planner/presentation/screens/shared_plan_screen.dart';
import 'package:frontend/features/recipes/presentation/screens/shared_recipe_screen.dart';
import 'package:frontend/features/recipes/data/repositories/recipe_repository.dart';
import 'package:frontend/features/recipes/presentation/bloc/recipe_bloc.dart';
import 'package:frontend/features/recipes/presentation/screens/recipes_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

Future<String?> _authRedirect(BuildContext context, GoRouterState state) async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('jwt_token');
  final isAuthenticated = token != null && token.isNotEmpty;
  final isOnLoginPage = state.matchedLocation == '/login';

  if (!isAuthenticated &&
      !isOnLoginPage &&
      !state.matchedLocation.startsWith('/share')) {
    return '/login';
  }
  if (isAuthenticated && isOnLoginPage) {
    return '/planner';
  }
  return null;
}

CustomTransitionPage buildPageWithDefaultTransition<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
        child: child,
      );
    },
  );
}

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/login',
  redirect: _authRedirect,
  routes: [
    GoRoute(
      path: '/login',
      pageBuilder: (context, state) => buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: BlocProvider(
          create: (context) => AuthBloc(AuthRepository()),
          child: const LoginScreen(),
        ),
      ),
    ),
    GoRoute(
      path: '/planner',
      pageBuilder: (context, state) => buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => PlannerBloc(MealPlanRepository()),
            ),
            BlocProvider(create: (context) => RecipeBloc(RecipeRepository())),
          ],
          child: const PlannerScreen(),
        ),
      ),
    ),
    GoRoute(
      path: '/recipes',
      pageBuilder: (context, state) {
        final action = state.uri.queryParameters['action'];
        return buildPageWithDefaultTransition(
          context: context,
          state: state,
          child: BlocProvider(
            create: (context) => RecipeBloc(RecipeRepository()),
            child: RecipesScreen(autoShowAdd: action == 'add'),
          ),
        );
      },
    ),
    GoRoute(
      path: '/list',
      pageBuilder: (context, state) {
        final weekDate = state.uri.queryParameters['week'] ?? '';
        final planId = state.uri.queryParameters['plan_id'] ?? '';
        return buildPageWithDefaultTransition(
          context: context,
          state: state,
          child: BlocProvider(
            create: (context) => GroceryBloc(GroceryRepository()),
            child: GroceryListScreen(weekStartDate: weekDate, planId: planId),
          ),
        );
      },
    ),
    GoRoute(
      path: '/share/:uuid',
      pageBuilder: (context, state) {
        final uuid = state.pathParameters['uuid']!;
        return buildPageWithDefaultTransition(
          context: context,
          state: state,
          child: SharedPlanScreen(uuid: uuid),
        );
      },
    ),
    GoRoute(
      path: '/share/recipe/:uuid',
      pageBuilder: (context, state) {
        final uuid = state.pathParameters['uuid']!;
        return buildPageWithDefaultTransition(
          context: context,
          state: state,
          child: SharedRecipeScreen(uuid: uuid),
        );
      },
    ),
  ],
);
