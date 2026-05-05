# ⚙️ Backend API Documentation

This directory contains the Django REST Framework (DRF) backend for the application.

## 📡 API Endpoints

The following table explicitly outlines the functional endpoints built into the backend system.

| Endpoint | Method | Auth Required | Purpose |
| :--- | :--- | :--- | :--- |
| `/api/users/register/` | POST | No | Register a new user |
| `/api/users/login/` | POST | No | Authenticate user and establish session |
| `/api/users/logout/` | POST | Yes | Terminate current user session |
| `/api/recipes/` | GET | Yes | List all available recipes |
| `/api/recipes/<int:pk>/` | GET | Yes | Retrieve details for a specific recipe |
| `/api/recipes/tags/` | GET | Yes | List available dietary tags |
| `/api/recipes/ingredients/suggestions/` | GET | Yes | Retrieve ingredient suggestions for search |
| `/api/mealplans/` | GET | Yes | Retrieve user's weekly meal plans |
| `/api/mealplans/item/` | POST | Yes | Add a recipe to a specific meal plan slot |
| `/api/mealplans/item/<int:pk>/` | DELETE | Yes | Remove a recipe from a meal plan |
| `/api/mealplans/copy/` | POST | Yes | Copy a previous week's meal plan |
| `/api/mealplans/share/<uuid:uuid>/` | GET | No | Access a read-only shared meal plan |
| `/api/mealplans/nutrition/weekly/` | GET | Yes | Retrieve a weekly nutrition summary |
| `/api/grocery/` | GET | Yes | Retrieve the current grocery list |
| `/api/grocery/generate/` | POST | Yes | Generate grocery list from planned meals |
| `/api/grocery/item/` | POST | Yes | Add a custom item to the grocery list |
| `/api/grocery/item/<int:pk>/` | PUT/PATCH | Yes | Update an item (e.g., mark as purchased) |

## 📦 Standard JSON Response Format

All API responses strictly adhere to a standardized schema using a `BaseAPITestCase` structure.

### ✅ Successful Request
```json
{
    "success": true,
    "message": "Data retrieved successfully.",
    "data": {
        "id": 1,
        "name": "Grilled Chicken Salad",
        "prep_time": "15 mins"
    }
}
```

### ❌ Failed Request
```json
{
    "success": false,
    "message": "Authentication required to access this resource.",
    "data": null
}
```
