from core.test_utils import BaseAPITestCase
from django.contrib.auth import get_user_model
from apps.recipes.models import Recipe
from apps.meal_plans.models import MealPlan, MealPlanItem

User = get_user_model()

class NutritionMathTestCase(BaseAPITestCase):
    def setUp(self):
        # BaseAPITestCase already sets up self.client using SchemaEnforcingClient
        self.user = User.objects.create_user(email='test@test.com', password='password123', phone_number='1234567890')
        self.client.force_authenticate(user=self.user)
        self.recipe1 = Recipe.objects.create(
            user=self.user, name='Chicken Salad', instructions='Mix', prep_time_minutes=10,
            calories=400, protein_g=30.0, carbs_g=10.0, fat_g=20.0
        )
        self.recipe2 = Recipe.objects.create(
            user=self.user, name='Beef Stew', instructions='Cook', prep_time_minutes=60,
            calories=600, protein_g=40.0, carbs_g=30.0, fat_g=25.0
        )
        self.plan = MealPlan.objects.create(user=self.user, week_start_date='2026-05-04')
        MealPlanItem.objects.create(meal_plan=self.plan, recipe=self.recipe1, day_of_week=0, meal_type='lunch')
        MealPlanItem.objects.create(meal_plan=self.plan, recipe=self.recipe2, day_of_week=0, meal_type='dinner')
        MealPlanItem.objects.create(meal_plan=self.plan, recipe=self.recipe1, day_of_week=1, meal_type='lunch')

    def test_weekly_nutrition_math(self):
        nutrition = self.plan.weekly_nutrition
        self.assertEqual(nutrition['calories'], 1400)
        self.assertEqual(nutrition['protein_g'], 100.0)
        self.assertEqual(nutrition['carbs_g'], 50.0)
        self.assertEqual(nutrition['fat_g'], 65.0)

    def test_daily_nutrition_math(self):
        daily_nutrition = self.plan.daily_nutrition(day_of_week=0)
        self.assertEqual(daily_nutrition['calories'], 1000)
        self.assertEqual(daily_nutrition['protein_g'], 70.0)
        self.assertEqual(daily_nutrition['carbs_g'], 40.0)
        self.assertEqual(daily_nutrition['fat_g'], 45.0)

        daily_nutrition_day_1 = self.plan.daily_nutrition(day_of_week=1)
        self.assertEqual(daily_nutrition_day_1['calories'], 400)
        self.assertEqual(daily_nutrition_day_1['protein_g'], 30.0)

    def test_get_meal_plan_schema(self):
        # Explicitly test that fetching a meal plan passes the Schema validation
        response = self.client.get(f'/api/mealplans/?week_start_date=2026-05-04')
        self.assertEqual(response.status_code, 200)
        self.assertTrue(response.data['success'])
