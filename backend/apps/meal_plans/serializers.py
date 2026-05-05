from rest_framework import serializers
from apps.meal_plans.models import MealPlan, MealPlanItem
from apps.recipes.serializers import RecipeSerializer

class MealPlanItemSerializer(serializers.ModelSerializer):
    recipe_detail = RecipeSerializer(source='recipe', read_only=True)

    class Meta:
        model = MealPlanItem
        fields = ['id', 'recipe', 'recipe_detail', 'day_of_week', 'meal_type']

class MealPlanSerializer(serializers.ModelSerializer):
    items = MealPlanItemSerializer(many=True, read_only=True)

    class Meta:
        model = MealPlan
        fields = ['id', 'user', 'week_start_date', 'share_token', 'items', 'weekly_nutrition']
        read_only_fields = ['user', 'share_token']

class MealPlanCreateSerializer(serializers.ModelSerializer):
    class Meta:
        model = MealPlan
        fields = ['id', 'week_start_date']

class MealPlanItemCreateSerializer(serializers.ModelSerializer):
    class Meta:
        model = MealPlanItem
        fields = ['id', 'meal_plan', 'recipe', 'day_of_week', 'meal_type']
