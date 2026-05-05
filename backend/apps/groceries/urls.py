from django.urls import path
from apps.groceries.views import GroceryGenerateView, GroceryListView, GroceryItemUpdateView, GroceryItemCreateView

urlpatterns = [
    path('', GroceryListView.as_view(), name='grocery-list'),
    path('generate/', GroceryGenerateView.as_view(), name='grocery-generate'),
    path('item/', GroceryItemCreateView.as_view(), name='grocery-item-create'),
    path('item/<int:pk>/', GroceryItemUpdateView.as_view(), name='grocery-item-update'),
]
