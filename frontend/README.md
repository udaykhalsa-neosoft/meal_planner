# 🌐 Frontend Architecture

This directory contains the Flutter Web application for the Meal Planner.

## 🧠 State Management: BLoC
The application relies on the **BLoC (Business Logic Component)** pattern for robust state management. 
*   **Separation of Concerns:** Business logic is entirely decoupled from the UI. User interactions trigger `Events`, and the BLoC yields corresponding `States` (e.g., `LoadingState`, `LoadedState`, `ErrorState`).
*   **Predictability:** This unidirectional data flow ensures that complex operations like aggregating grocery lists or dragging-and-dropping recipes onto specific days remain highly predictable and easily testable.

## 🛣️ Routing Strategy: `go_router`
We use **`go_router`** for declarative routing and deep linking capabilities natively suited for the web.
*   **Path Management:** It efficiently maps URLs (e.g., `/login`, `/planner`, `/share/:uuid`) to their respective screens.
*   **Authentication Guards:** `go_router` manages redirect logic out of the box. If an unauthenticated user attempts to access the `/planner` route, they are seamlessly redirected back to the `/login` screen without visual judder.

## 🎨 Design System: Global Glassmorphism
The visual identity of the app relies heavily on a premium **Glassmorphism** aesthetic.
*   **Implementation:** The effect is globally applied using a combination of `BackdropFilter` with `ImageFilter.blur` layered over vivid, animated CSS/Flutter gradient backgrounds.
*   **Containers:** Recipe cards, modals, and the sidebar utilize semi-transparent white backgrounds (e.g., `Colors.white.withOpacity(0.15)`), distinct white borders, and subtle drop shadows.
*   **Performance Safety:** Where heavy blurring impacts Flutter Web's rendering engine, optimizations such as `ClipRect` are applied to constrain blur effects strictly within widget bounds, preventing layout overflows and `LateInitializationError` rendering artifacts.
