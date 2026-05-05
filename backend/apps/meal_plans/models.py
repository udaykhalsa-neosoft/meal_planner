from django.db import models
from django.conf import settings
from apps.recipes.models import Recipe
import uuid

class MealPlan(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE)
    week_start_date = models.DateField()
    share_token = models.UUIDField(default=uuid.uuid4, editable=False, unique=True)

    def __str__(self):
        return f"{self.user.email} - Week of {self.week_start_date}"

    @property
    def weekly_nutrition(self):
        totals = {'calories': 0, 'protein_g': 0.0, 'carbs_g': 0.0, 'fat_g': 0.0}
        for item in self.items.all():
            if item.recipe.calories: totals['calories'] += item.recipe.calories
            if item.recipe.protein_g: totals['protein_g'] += item.recipe.protein_g
            if item.recipe.carbs_g: totals['carbs_g'] += item.recipe.carbs_g
            if item.recipe.fat_g: totals['fat_g'] += item.recipe.fat_g
        return totals

    def daily_nutrition(self, day_of_week):
        totals = {'calories': 0, 'protein_g': 0.0, 'carbs_g': 0.0, 'fat_g': 0.0}
        for item in self.items.filter(day_of_week=day_of_week):
            if item.recipe.calories: totals['calories'] += item.recipe.calories
            if item.recipe.protein_g: totals['protein_g'] += item.recipe.protein_g
            if item.recipe.carbs_g: totals['carbs_g'] += item.recipe.carbs_g
            if item.recipe.fat_g: totals['fat_g'] += item.recipe.fat_g
        return totals

class MealPlanItem(models.Model):
    MEAL_CHOICES = [
        ('Breakfast', 'Breakfast'),
        ('Lunch', 'Lunch'),
        ('Dinner', 'Dinner'),
        ('Snack', 'Snack'),
    ]

    meal_plan = models.ForeignKey(MealPlan, on_delete=models.CASCADE, related_name='items')
    recipe = models.ForeignKey(Recipe, on_delete=models.CASCADE)
    day_of_week = models.IntegerField(choices=[(i, i) for i in range(7)]) # 0-6
    meal_type = models.CharField(max_length=20, choices=MEAL_CHOICES)

    def __str__(self):
        return f"{self.meal_plan.week_start_date} Day {self.day_of_week} {self.meal_type}: {self.recipe.name}"
