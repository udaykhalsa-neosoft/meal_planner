from core.test_utils import BaseAPITestCase
from django.urls import reverse
from rest_framework import status
from apps.users.models import User
from apps.recipes.models import Recipe, RecipeIngredient
from apps.meal_plans.models import MealPlan, MealPlanItem
from apps.groceries.models import GroceryList, GroceryItem
import datetime

class GroceryAggregationTests(BaseAPITestCase):
    def setUp(self):
        # BaseAPITestCase already sets up self.client using SchemaEnforcingClient
        self.user = User.objects.create_user(email='test@example.com', password='password123')
        self.client.force_authenticate(user=self.user)

        # Create Recipe 1
        self.recipe1 = Recipe.objects.create(
            user=self.user,
            name='Pasta',
            instructions='Boil pasta',
            prep_time_minutes=15
        )
        RecipeIngredient.objects.create(recipe=self.recipe1, name='Pasta', quantity=200, unit='g', category='Pantry')
        RecipeIngredient.objects.create(recipe=self.recipe1, name='Tomato Sauce', quantity=1, unit='jar', category='Pantry')

        # Create Recipe 2
        self.recipe2 = Recipe.objects.create(
            user=self.user,
            name='Chicken Pasta',
            instructions='Cook chicken, add to pasta',
            prep_time_minutes=30
        )
        RecipeIngredient.objects.create(recipe=self.recipe2, name='Pasta', quantity=150, unit='g', category='Pantry')
        RecipeIngredient.objects.create(recipe=self.recipe2, name='Chicken Breast', quantity=2, unit='pieces', category='Meat')

        # Create Meal Plan
        self.meal_plan = MealPlan.objects.create(
            user=self.user,
            week_start_date=datetime.date.today()
        )
        MealPlanItem.objects.create(meal_plan=self.meal_plan, recipe=self.recipe1, day_of_week=0, meal_type='Dinner')
        MealPlanItem.objects.create(meal_plan=self.meal_plan, recipe=self.recipe2, day_of_week=1, meal_type='Dinner')

    def test_grocery_aggregation(self):
        url = reverse('grocery-generate')
        response = self.client.post(url, {'meal_plan_id': self.meal_plan.id}, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(response.data['success'], True)

        grocery_list = GroceryList.objects.get(user=self.user, week_start_date=self.meal_plan.week_start_date)
        items = GroceryItem.objects.filter(grocery_list=grocery_list)
        
        self.assertEqual(items.count(), 3)
        
        pasta = items.get(name__iexact='Pasta')
        self.assertEqual(pasta.quantity, 350.0)
        self.assertEqual(pasta.unit.lower(), 'g')

        sauce = items.get(name__iexact='Tomato Sauce')
        self.assertEqual(sauce.quantity, 1.0)
        self.assertEqual(sauce.unit.lower(), 'jar')
        
        chicken = items.get(name__iexact='Chicken Breast')
        self.assertEqual(chicken.quantity, 2.0)
        self.assertEqual(chicken.unit.lower(), 'pieces')

    def test_manual_adjustment(self):
        # Create list first
        grocery_list = GroceryList.objects.create(user=self.user, week_start_date=datetime.date.today())
        item = GroceryItem.objects.create(grocery_list=grocery_list, name='Milk', quantity=1.0, unit='L', category='Dairy')
        
        # Test updating quantity (KPI 16)
        response = self.client.patch(f'/api/grocery/item/{item.id}/', {'quantity': 2.0}, format='json')
        self.assertEqual(response.status_code, 200)
        item.refresh_from_db()
        self.assertEqual(item.quantity, 2.0)

    def test_custom_item_addition(self):
        grocery_list = GroceryList.objects.create(user=self.user, week_start_date=datetime.date.today())
        
        # Test adding custom item (KPI 17)
        response = self.client.post('/api/grocery/item/', {
            'grocery_list': grocery_list.id,
            'name': 'Chips',
            'quantity': 1,
            'unit': 'bag',
            'category': 'Snacks'
        }, format='json')
        
        self.assertEqual(response.status_code, 201)
        self.assertEqual(GroceryItem.objects.filter(name='Chips').count(), 1)
