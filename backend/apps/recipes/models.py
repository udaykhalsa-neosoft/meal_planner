from django.db import models
from django.conf import settings
import uuid

class Recipe(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE)
    name = models.CharField(max_length=255)
    share_token = models.UUIDField(null=True, blank=True)
    instructions = models.TextField()
    prep_time_minutes = models.IntegerField()
    calories = models.IntegerField(null=True, blank=True)
    protein_g = models.FloatField(null=True, blank=True)
    carbs_g = models.FloatField(null=True, blank=True)
    fat_g = models.FloatField(null=True, blank=True)
    is_public = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return self.name

    def save(self, *args, **kwargs):
        if not self.share_token:
            self.share_token = uuid.uuid4()
        super().save(*args, **kwargs)

class RecipeTag(models.Model):
    name = models.CharField(max_length=100)
    recipe = models.ManyToManyField(Recipe, related_name='tags')

    def __str__(self):
        return self.name

class RecipeIngredient(models.Model):
    recipe = models.ForeignKey(Recipe, on_delete=models.CASCADE, related_name='ingredients')
    name = models.CharField(max_length=255)
    quantity = models.FloatField()
    unit = models.CharField(max_length=50)
    category = models.CharField(max_length=100)

    def __str__(self):
        return f"{self.quantity} {self.unit} {self.name}"
