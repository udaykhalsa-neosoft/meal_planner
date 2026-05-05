# Technical PRD: Implementation Spec

*Note: This PRD translates the `00_master_kpi_manifest.md` into exact technical specifications for the agents.*

## 1. Database Schema Specifications
*   **User:** Custom User model (Email as username, hashed password).
*   **Recipe:** `id`, `user` (FK), `name`, `instructions`, `prep_time_minutes`, `calories`, `protein_g`, `carbs_g`, `fat_g`, `is_public` (bool for sharing).
*   **RecipeIngredient:** `id`, `recipe` (FK), `name`, `quantity`, `unit`, `category` (Produce, Dairy, etc.).
*   **RecipeTag:** `id`, `recipe` (M2M), `name` (e.g., Breakfast, Vegetarian).
*   **MealPlan:** `id`, `user` (FK), `week_start_date`, `share_token` (UUID for read-only URL).
*   **MealPlanItem:** `id`, `meal_plan` (FK), `recipe` (FK), `day_of_week` (0-6), `meal_type` (Breakfast/Lunch/Dinner/Snack).
*   **GroceryList:** `id`, `user` (FK), `week_start_date`.
*   **GroceryItem:** `id`, `grocery_list` (FK), `name`, `quantity`, `unit`, `category`, `is_purchased` (bool).

## 2. Business Logic Specifications
*   **Grocery Aggregation (KPI 14 & 15):** The backend endpoint `POST /api/grocery/generate/` will accept a `meal_plan_id`. It will query all `RecipeIngredient`s attached to that plan. It will group by `name` and `unit`, summing the `quantity`. It will group by `category` and save to `GroceryItem`.
*   **Weekly Copying (KPI 12):** Endpoint `POST /api/mealplans/copy/` takes `source_week_date` and `target_week_date`. Clones all `MealPlanItem`s.
*   **Shareable URL (KPI 13):** `GET /api/mealplans/share/<uuid>/` returns the meal plan payload without requiring JWT authentication.

## 3. UI/UX Specifications
*   **Planner Layout (KPI 27 & 29):** Desktop = 7-column grid. Mobile = Vertical list. Must support drag-and-drop or tap-to-select.
*   **Grocery Layout (KPI 28):** Segmented lists grouped by category headers. Checkboxes mapped to the high-impact accent color.