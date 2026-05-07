from django.contrib import admin
from .models import MealPlan, MealPlanItem

class MealPlanItemInline(admin.TabularInline):
    model = MealPlanItem
    extra = 1

@admin.register(MealPlan)
class MealPlanAdmin(admin.ModelAdmin):
    list_display = ('user', 'week_start_date', 'share_token')
    list_filter = ('week_start_date',)
    search_fields = ('user__email',)
    inlines = [MealPlanItemInline]
    readonly_fields = ('share_token',)

@admin.register(MealPlanItem)
class MealPlanItemAdmin(admin.ModelAdmin):
    list_display = ('meal_plan', 'day_of_week', 'meal_type', 'recipe')
    list_filter = ('day_of_week', 'meal_type', 'meal_plan__week_start_date')
    search_fields = ('recipe__name', 'meal_plan__user__email')
