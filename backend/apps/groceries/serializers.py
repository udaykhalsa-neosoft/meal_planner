from rest_framework import serializers
from apps.groceries.models import GroceryList, GroceryItem

class GroceryItemSerializer(serializers.ModelSerializer):
    class Meta:
        model = GroceryItem
        fields = ['id', 'grocery_list', 'name', 'quantity', 'unit', 'category', 'is_purchased']

class GroceryListSerializer(serializers.ModelSerializer):
    items = GroceryItemSerializer(many=True, read_only=True)

    class Meta:
        model = GroceryList
        fields = ['id', 'user', 'week_start_date', 'items']
        read_only_fields = ['user']
