# Phase 2: Flutter Web Frontend Execution Plan

## Pre-Flight Check
You must review the generated Django `urls.py` and `views.py` from Phase 1 to understand the JSON payloads. Read `04_ui_ux_designer.md` for the Glassmorphism styling rules. 

**CRITICAL:** This is a Flutter WEB application, not a mobile app. You must strictly adhere to web-first development principles.

## Flutter Web Specific Principles (MUST FOLLOW)
*   **URL Routing & Deep Linking:** You MUST use a web-friendly router like `go_router` to ensure the browser's address bar updates correctly and supports browser forward/back navigation.
*   **Hover & Mouse States:** Since users will navigate with a mouse, implement explicit hover effects (using `InkWell` hover colors, `MouseRegion`, and `SystemMouseCursors.click`) on all interactive elements.
*   **Web Layout Constraints:** Do not let UI elements stretch infinitely on widescreen monitors. Use `ConstrainedBox`, `Center`, and `LayoutBuilder` to cap the maximum width of the main content area (e.g., max-width: 1200px) to maintain a clean desktop layout.
*   **Selectable Text:** Use `SelectableText` instead of `Text` for readable content like recipe ingredients, descriptions, and instructions so users can easily copy and paste information.
*   **Scrollbars:** Ensure `Scrollbar` widgets are wrapped around scrollable areas, as desktop users expect visual scroll indicators.

## Execution Steps (One file at a time)
1.  **Core Architecture & Routing:** Scaffold `/lib` folders (`core/`, `features/`). Initialize `go_router` with distinct paths (`/login`, `/planner`, `/recipes`, `/list`).
2.  **Theme Engine:** Generate `app_theme.dart`. Implement the dark glassmorphism styling, backdrop filters, and the high-impact accent color. Ensure desktop hover states are defined in the theme.
3.  **Network Layer:** Generate the `dio` client singleton. Add JWT interceptors and the JSON response parser (to extract `data` from the `{'success'...}` wrapper).
4.  **Auth Feature:** Generate AuthBLoC, Login Screen, and Registration Screen.
5.  **Recipe Feature:** Generate models, repository, RecipeBLoC, and the Library UI. Implement search and tag filtering UI using web-friendly dropdowns and inputs.
6.  **Meal Planner Feature:** Generate PlannerBLoC and the Weekly UI. Implement the responsive grid (desktop) to vertical list (mobile web) layout and the "Copy Week" button.
7.  **Grocery List Feature:** Generate GroceryBLoC. Build the categorized list UI with strike-through states and checkmarks.