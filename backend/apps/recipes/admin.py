from django.contrib import admin
from .models import Recipe, RecipeTag, RecipeIngredient

class RecipeIngredientInline(admin.TabularInline):
    model = RecipeIngredient
    extra = 1

@admin.register(Recipe)
class RecipeAdmin(admin.ModelAdmin):
    list_display = ('name', 'user', 'prep_time_minutes', 'calories', 'is_public', 'created_at')
    list_filter = ('is_public', 'created_at', 'user')
    search_fields = ('name', 'instructions', 'user__email')
    inlines = [RecipeIngredientInline]
    readonly_fields = ('created_at', 'updated_at', 'share_token')

@admin.register(RecipeTag)
class RecipeTagAdmin(admin.ModelAdmin):
    list_display = ('name',)
    search_fields = ('name',)

@admin.register(RecipeIngredient)
class RecipeIngredientAdmin(admin.ModelAdmin):
    list_display = ('name', 'recipe', 'quantity', 'unit', 'category')
    list_filter = ('category',)
    search_fields = ('name', 'recipe__name', 'category')
