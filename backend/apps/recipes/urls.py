from django.urls import path
from apps.recipes.views import RecipeListView, RecipeDetailView, RecipeTagListView, IngredientSuggestionView, RecipeShareView

urlpatterns = [
    path('', RecipeListView.as_view(), name='recipe-list'),
    path('tags/', RecipeTagListView.as_view(), name='recipe-tags'),
    path('ingredients/suggestions/', IngredientSuggestionView.as_view(), name='ingredient-suggestions'),
    path('<int:pk>/', RecipeDetailView.as_view(), name='recipe-detail'),
    path('share/<uuid:uuid>/', RecipeShareView.as_view(), name='recipe-share'),
]
