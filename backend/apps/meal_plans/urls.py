from django.urls import path
from apps.meal_plans.views import MealPlanListView, MealPlanItemView, MealPlanCopyView, MealPlanShareView, MealPlanNutritionView

urlpatterns = [
    path('', MealPlanListView.as_view(), name='mealplan-list'),
    path('item/', MealPlanItemView.as_view(), name='mealplan-item-create'),
    path('item/<int:pk>/', MealPlanItemView.as_view(), name='mealplan-item-delete'),
    path('copy/', MealPlanCopyView.as_view(), name='mealplan-copy'),
    path('share/<uuid:uuid>/', MealPlanShareView.as_view(), name='mealplan-share'),
    path('nutrition/weekly/', MealPlanNutritionView.as_view(), name='mealplan-nutrition-weekly'),
]
