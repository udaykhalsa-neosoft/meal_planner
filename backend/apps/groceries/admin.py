from django.contrib import admin
from .models import GroceryList, GroceryItem

class GroceryItemInline(admin.TabularInline):
    model = GroceryItem
    extra = 1

@admin.register(GroceryList)
class GroceryListAdmin(admin.ModelAdmin):
    list_display = ('user', 'week_start_date')
    list_filter = ('week_start_date',)
    search_fields = ('user__email',)
    inlines = [GroceryItemInline]

@admin.register(GroceryItem)
class GroceryItemAdmin(admin.ModelAdmin):
    list_display = ('name', 'grocery_list', 'quantity', 'unit', 'category', 'is_purchased')
    list_filter = ('category', 'is_purchased', 'grocery_list__week_start_date')
    search_fields = ('name', 'category', 'grocery_list__user__email')
    list_editable = ('is_purchased', 'quantity', 'unit')
