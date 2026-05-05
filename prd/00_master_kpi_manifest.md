# 👑 MASTER KPI MANIFEST (SOURCE OF TRUTH)

## STRICT DIRECTIVE FOR ALL AGENTS
**READ THIS FILE FIRST.** This document is the absolute, immutable scope of the project. If a feature, field, or UI element is NOT explicitly required to fulfill one of the KPIs below, **DO NOT BUILD IT.** 

Any generated code must directly correlate to passing a specific KPI listed here.

## The KPIs (Pass/Fail)

### 🔐 User Management & Authentication

| # | KPI | Verification Method |
| :-- | :-- | :-- |
| 1 | User can register with email and password | Create a new account via UI; confirm success redirect/message. |
| 2 | Registered user can log in successfully | Log in with created credentials; session established. |
| 3 | Invalid login credentials are rejected with appropriate error | Attempt login with wrong password; see error message. |
| 4 | Session persists after browser restart | Close and reopen browser; user remains logged in. |
| 5 | User can log out and session is terminated | Click logout; attempt to access planner; redirected to login. |
| 6 | Password is stored hashed (not plaintext) | Inspect database; password column contains bcrypt hash or similar. |

---

### 🍽️ Meal Planning

| # | KPI | Verification Method |
| :-- | :-- | :-- |
| 7 | User can create weekly meal plan with breakfast, lunch, dinner slots | Drag recipes to days; plan saved. |
| 8 | User can add custom recipes to recipe library | Create recipe; appears in library. |
| 9 | Recipe includes name, ingredients, instructions, prep time | View recipe; all fields present. |
| 10 | User can edit/delete recipes | Modify recipe, save; changes reflected. |
| 11 | Meal plan displays for current week with navigation to other weeks | View planner; week navigation works. |
| 12 | User can copy previous week's plan | Click copy; plan duplicated. |
| 13 | Plan can be shared via URL (read‑only) | Generate share link; opens plan without login. |

---

### 🛒 Grocery List Generation

| # | KPI | Verification Method |
| :-- | :-- | :-- |
| 14 | Click "Generate Grocery List" aggregates ingredients from planned meals | Generate list; ingredients from all recipes appear. |
| 15 | Ingredients are grouped by category (produce, dairy, etc.) | View grocery list; categories shown. |
| 16 | User can adjust quantities manually | Edit quantity; saved. |
| 17 | User can add custom items to grocery list | Add item; appears in list. |
| 18 | User can mark items as purchased (check off) | Check item; strikethrough applied. |
| 19 | Grocery list persists across sessions | Close browser, reopen; list still present. |

---

### 📊 Nutrition Tracking (Basic)

| # | KPI | Verification Method |
| :-- | :-- | :-- |
| 20 | Recipe can have nutritional info (calories, protein, carbs, fat) | Enter nutrition data; saved. |
| 21 | Daily nutrition summary calculated from planned meals | View daily summary; totals correct. |
| 22 | Weekly nutrition report available | Generate report; shows weekly totals. |

---

### 🔍 Search & Organization

| # | KPI | Verification Method |
| :-- | :-- | :-- |
| 23 | User can search recipes by name, ingredient, cuisine | Type search term; matching recipes appear. |
| 24 | User can filter recipes by dietary tags (vegetarian, gluten‑free, etc.) | Apply filter; only matching recipes shown. |
| 25 | User can sort recipes by prep time, calories, popularity | Select sort option; order changes. |
| 26 | Recipe categories (breakfast, lunch, dinner, snack) | Assign category; filtering works. |

---

### 📱 Responsive Design

| # | KPI | Verification Method |
| :-- | :-- | :-- |
| 27 | Weekly planner adapts to mobile (vertical layout) | Resize to mobile; days stack vertically. |
| 28 | Grocery list readable on small screens | View list on mobile; items clear. |
| 29 | Touch‑friendly drag‑and‑drop for meal planning (if implemented) | Drag recipe on mobile; works. |

---

### 🐳 Docker & Deployment

| # | KPI | Verification Method |
| :-- | :-- | :-- |
| 30 | `docker-compose up` builds and starts the application without errors | Run command; observe successful container startup. |
| 31 | Application is accessible at `http://localhost:3000` | Open browser to URL; login page loads. |
| 32 | Database file persists in a Docker volume/mount | Stop and restart container; previously created plans remain. |
| 33 | All application features work inside the Docker container | Perform a smoke test (create recipe, plan meals, generate grocery list). |

---

### 🧪 Testing & Documentation

| # | KPI | Verification Method |
| :-- | :-- | :-- |
| 34 | Unit test exists for grocery list aggregation | Check test suite; run tests; verify pass. |
| 35 | Unit test exists for recipe validation | Check test suite; run tests; verify pass. |
| 36 | Unit test exists for nutrition calculation | Check test suite; run tests; verify pass. |
| 37 | All unit tests pass | Run test command; observe all green. |
| 38 | README.md contains clear Docker setup instructions | Read README; follow steps; app starts without guesswork. |
| 39 | API endpoints are documented (in README or separate file) | Locate documentation; contains list of endpoints and example payloads. |

---
