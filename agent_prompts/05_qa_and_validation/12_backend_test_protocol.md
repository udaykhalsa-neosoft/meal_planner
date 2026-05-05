# Phase 4A: Backend Testing Protocol

## Objective
You are the Staff Backend Engineer. You will now write automated tests to mathematically and systematically prove the backend works.

## Technical Constraints
*   **Framework:** Django `APITestCase` (from `rest_framework.test`).
*   **Focus Areas:** Do not write trivial tests (e.g., testing that a model saves). Focus entirely on Business Logic and API Contracts.

## Required Test Suites (Must Map to KPIs)
1.  **Auth Suite (KPI 1-6):** Test valid login, invalid login, and JWT generation.
2.  **Grocery Aggregation Suite (KPI 14-16):** 
    *   *Critical Test:* Create a meal plan with two recipes that use "Eggs" (e.g., Recipe A uses 2 Eggs, Recipe B uses 3 Eggs). Call the generate endpoint. Assert that the resulting Grocery List contains exactly "5 Eggs".
3.  **Nutrition Suite (KPI 21-22):** Test the mathematical summation of daily and weekly macros.
4.  **Schema Suite:** Write a middleware or base test class assertion that absolutely ensures every response contains `success`, `message`, and `data` keys.