# Phase 2: Flutter Web Frontend Implementation Plan

This plan outlines the initialization and architectural scaffolding for the Flutter Web frontend of the Meal Planner application. It strictly adheres to the "Neon Glass" UI aesthetic, the BLoC state management pattern, and web-first development directives.

## User Review Required

Please review the proposed folder structure, dependency list, and routing paths. If they look correct, approve this plan so I can initialize the project and begin Step 1.

## Proposed Changes

### 1. Flutter Project Initialization
- Create a new Flutter project named `frontend` targeting the web platform inside the workspace root.
- Clean up the default `main.dart` boilerplate.

### 2. Dependencies (`pubspec.yaml`)
I will install the following packages to power our enterprise architecture:
- **State Management:** `flutter_bloc`, `equatable`
- **Networking:** `dio`
- **Routing:** `go_router`
- **Data Modeling:** `freezed_annotation`, `json_annotation`
- **Local Storage:** `shared_preferences` (for persisting the JWT)
- **Code Generation (Dev):** `build_runner`, `freezed`, `json_serializable`

### 3. Core Architecture Scaffold
I will establish the following enterprise directory structure under `lib/`:
```text
lib/
├── core/
│   ├── router/          # go_router configuration
│   ├── network/         # Dio client and interceptors
│   ├── theme/           # "Neon Glass" styles, colors, and typography
│   └── error/           # Centralized failure/exception models
└── features/
    ├── auth/            # Login, Registration, JWT parsing
    ├── recipes/         # Recipe library, search, and details
    ├── meal_planner/    # Weekly grid, copying, and sharing logic
    └── groceries/       # Aggregated grocery list UI
```

### 4. Routing Setup (`app_router.dart`)
I will initialize `go_router` with the following distinct paths to ensure web-friendly URLs and deep linking:
- `/login` (Initial redirect if unauthenticated)
- `/planner` (Default authenticated route)
- `/recipes` (Recipe Library)
- `/list` (Grocery List)

## Verification Plan

### Automated Compilation
- Run `flutter pub get` and `dart run build_runner build` to verify that all dependencies and generated files compile without errors.
- Ensure the project successfully builds for the web platform via `flutter build web`.

### Manual Testing
- Serve the application locally and verify that the initial route correctly lands on `/login` and the browser address bar accurately reflects the routing state.
