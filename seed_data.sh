#!/bin/bash

BASE_URL="http://127.0.0.1:8000/api"

echo "1. Registering User..."
curl -s -X POST "$BASE_URL/users/register/" \
     -H "Content-Type: application/json" \
     -d '{"email": "chef@example.com", "password": "password123", "phone_number": "1234567890"}' | python3 -m json.tool

echo -e "\n2. Logging in..."
LOGIN_RESPONSE=$(curl -s -X POST "$BASE_URL/users/login/" \
     -H "Content-Type: application/json" \
     -d '{"email": "chef@example.com", "password": "password123"}')

TOKEN=$(echo $LOGIN_RESPONSE | python3 -c "import sys, json; print(json.load(sys.stdin)['data']['token'])")

if [ -z "$TOKEN" ]; then
    echo "Login failed. Response: $LOGIN_RESPONSE"
    exit 1
fi

echo "Token obtained."

echo -e "\n3. Creating Recipe 1 (Greek Salad)..."
RECIPE1_JSON=$(curl -s -X POST "$BASE_URL/recipes/" \
     -H "Authorization: Bearer $TOKEN" \
     -H "Content-Type: application/json" \
     -d '{
        "name": "Greek Salad",
        "instructions": "Chop tomatoes, cucumbers, onions. Add feta and olives. Drizzle with olive oil.",
        "prep_time_minutes": 15,
        "calories": 250,
        "protein_g": 5.0,
        "carbs_g": 10.0,
        "fat_g": 20.0,
        "is_public": true,
        "tags": ["Salad", "Healthy"],
        "ingredients": [
            {"name": "Tomato", "quantity": 2, "unit": "pcs", "category": "Produce"},
            {"name": "Cucumber", "quantity": 1, "unit": "pc", "category": "Produce"},
            {"name": "Feta Cheese", "quantity": 100, "unit": "g", "category": "Dairy"},
            {"name": "Olive Oil", "quantity": 2, "unit": "tbsp", "category": "Pantry"}
        ]
     }')
RECIPE1_ID=$(echo $RECIPE1_JSON | python3 -c "import sys, json; print(json.load(sys.stdin)['data']['id'])")

echo "Recipe 1 Created: ID $RECIPE1_ID"

echo -e "\n4. Creating Recipe 2 (Pasta Carbonara)..."
RECIPE2_JSON=$(curl -s -X POST "$BASE_URL/recipes/" \
     -H "Authorization: Bearer $TOKEN" \
     -H "Content-Type: application/json" \
     -d '{
        "name": "Pasta Carbonara",
        "instructions": "Boil pasta. Fry guanciale. Mix eggs and pecorino. Combine everything.",
        "prep_time_minutes": 20,
        "calories": 600,
        "protein_g": 25.0,
        "carbs_g": 70.0,
        "fat_g": 30.0,
        "is_public": true,
        "tags": ["Pasta", "Italian"],
        "ingredients": [
            {"name": "Pasta", "quantity": 200, "unit": "g", "category": "Pantry"},
            {"name": "Egg", "quantity": 2, "unit": "pcs", "category": "Dairy"},
            {"name": "Pecorino Romano", "quantity": 50, "unit": "g", "category": "Dairy"},
            {"name": "Black Pepper", "quantity": 1, "unit": "tsp", "category": "Pantry"}
        ]
     }')
RECIPE2_ID=$(echo $RECIPE2_JSON | python3 -c "import sys, json; print(json.load(sys.stdin)['data']['id'])")

echo "Recipe 2 Created: ID $RECIPE2_ID"

echo -e "\n5. Initializing Meal Plan for 2026-05-04..."
PLAN_JSON=$(curl -s -X POST "$BASE_URL/mealplans/" \
     -H "Authorization: Bearer $TOKEN" \
     -H "Content-Type: application/json" \
     -d '{"week_start_date": "2026-05-04"}')
PLAN_ID=$(echo $PLAN_JSON | python3 -c "import sys, json; print(json.load(sys.stdin)['data']['id'])")

echo "Meal Plan Initialized: ID $PLAN_ID"

echo -e "\n6. Adding items to Meal Plan..."
curl -s -X POST "$BASE_URL/mealplans/item/" \
     -H "Authorization: Bearer $TOKEN" \
     -H "Content-Type: application/json" \
     -d "{\"meal_plan\": $PLAN_ID, \"recipe\": $RECIPE1_ID, \"day_of_week\": 0, \"meal_type\": \"Lunch\"}" | python3 -m json.tool

curl -s -X POST "$BASE_URL/mealplans/item/" \
     -H "Authorization: Bearer $TOKEN" \
     -H "Content-Type: application/json" \
     -d "{\"meal_plan\": $PLAN_ID, \"recipe\": $RECIPE2_ID, \"day_of_week\": 0, \"meal_type\": \"Dinner\"}" | python3 -m json.tool

echo -e "\n7. Verifying Weekly Nutrition..."
curl -s -X GET "$BASE_URL/mealplans/" \
     -H "Authorization: Bearer $TOKEN" | python3 -m json.tool

echo -e "\n8. Generating Grocery List..."
curl -s -X POST "$BASE_URL/grocery/generate/" \
     -H "Authorization: Bearer $TOKEN" \
     -H "Content-Type: application/json" \
     -d "{\"week_start_date\": \"2026-05-04\"}" | python3 -m json.tool
