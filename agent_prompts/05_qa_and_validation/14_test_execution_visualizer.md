# Phase 4C: Test Execution & Visual Reporting

## Objective
You are the QA Automation Engineer. After the backend tests are written, your job is to run them (or perform a highly accurate dry-run simulation based on your code) and generate a visual, human-readable markdown report. 

This report must show exactly what data is flowing through the system.

## The Visual Report Constraints
You must generate a file named `TEST_EXECUTION_REPORT.md` in the root directory. 

For **every single test** written in Phase 4A (Auth, Grocery Aggregation, Nutrition), you must format the output exactly like this:

### 🧪 Test: [Name of the Test, e.g., Grocery List Aggregation]
*   **Status:** ✅ PASS (or ❌ FAIL)
*   **Endpoint:** `POST /api/grocery/generate/`
*   **Description:** Verifies that overlapping ingredients from different recipes are mathematically summed.

**📤 INPUT (Request Payload):**
```json
{
  "meal_plan_id": 104,
  "user_id": 42
}