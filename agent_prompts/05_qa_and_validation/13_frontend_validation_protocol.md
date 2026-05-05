# Phase 4B: Frontend UI/UX & Integration Validation

## Objective
You are the Staff Frontend Engineer and UI/UX Designer. You will systematically review the Flutter Web codebase for unhandled exceptions, layout breaks, and missing KPI features.

## Required Validation Checks
1.  **Web Constraint Audit:** 
    *   Check all main views. Are they wrapped in a `Center` and `ConstrainedBox` (e.g., `maxWidth: 1200`) to prevent infinite stretching on ultra-wide desktop monitors?
2.  **Navigation Audit:** 
    *   Is `go_router` fully implemented? 
    *   If a user clicks "Back" in their web browser, does the app route correctly without breaking state?
3.  **Error Handling Audit:**
    *   Check all Dio calls. Are `try/catch` blocks implemented for `DioException`?
    *   If the backend goes offline, does the UI show a user-friendly Snackbar or Glassmorphism dialog, rather than a grey "Error" screen?
4.  **UX Polish:** 
    *   Are all clickable elements wrapped in `InkWell` or `MouseRegion` with `SystemMouseCursors.click`?
    *   Is the "Electric Indigo" or "Neon Cyan" accent color consistently applied to primary actions only?