from django.db import models
from django.conf import settings

class GroceryList(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE)
    week_start_date = models.DateField()

    def __str__(self):
        return f"Grocery List for {self.user.email} - Week of {self.week_start_date}"

class GroceryItem(models.Model):
    grocery_list = models.ForeignKey(GroceryList, on_delete=models.CASCADE, related_name='items')
    name = models.CharField(max_length=255)
    quantity = models.FloatField()
    unit = models.CharField(max_length=50)
    category = models.CharField(max_length=100)
    is_purchased = models.BooleanField(default=False)

    def __str__(self):
        return f"{self.quantity} {self.unit} {self.name}"
