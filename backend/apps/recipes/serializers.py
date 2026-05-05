from rest_framework import serializers
from apps.recipes.models import Recipe, RecipeTag, RecipeIngredient

class RecipeIngredientSerializer(serializers.ModelSerializer):
    class Meta:
        model = RecipeIngredient
        fields = ['id', 'name', 'quantity', 'unit', 'category']

class RecipeTagSerializer(serializers.ModelSerializer):
    class Meta:
        model = RecipeTag
        fields = ['id', 'name']

class RecipeSerializer(serializers.ModelSerializer):
    ingredients = RecipeIngredientSerializer(many=True, read_only=True)
    tags = RecipeTagSerializer(many=True, read_only=True)

    class Meta:
        model = Recipe
        fields = [
            'id', 'user', 'name', 'share_token', 'instructions', 'prep_time_minutes',
            'calories', 'protein_g', 'carbs_g', 'fat_g', 'is_public',
            'ingredients', 'tags', 'created_at'
        ]
        read_only_fields = ['user']

class RecipeCreateSerializer(serializers.ModelSerializer):
    ingredients = RecipeIngredientSerializer(many=True, required=False)
    tags = serializers.ListField(child=serializers.CharField(max_length=100), write_only=True, required=False)

    class Meta:
        model = Recipe
        fields = [
            'id', 'name', 'instructions', 'prep_time_minutes',
            'calories', 'protein_g', 'carbs_g', 'fat_g', 'is_public',
            'ingredients', 'tags'
        ]

    def create(self, validated_data):
        ingredients_data = validated_data.pop('ingredients', [])
        tags_data = validated_data.pop('tags', [])
        
        recipe = Recipe.objects.create(**validated_data)
        
        for ingredient_data in ingredients_data:
            RecipeIngredient.objects.create(recipe=recipe, **ingredient_data)
            
        for tag_name in tags_data:
            tag, _ = RecipeTag.objects.get_or_create(name=tag_name)
            tag.recipe.add(recipe)
            
        return recipe

    def update(self, instance, validated_data):
        ingredients_data = validated_data.pop('ingredients', None)
        tags_data = validated_data.pop('tags', None)

        for attr, value in validated_data.items():
            setattr(instance, attr, value)
        instance.save()

        if ingredients_data is not None:
            instance.ingredients.all().delete()
            for ingredient_data in ingredients_data:
                RecipeIngredient.objects.create(recipe=instance, **ingredient_data)

        if tags_data is not None:
            instance.tags.clear()
            for tag_name in tags_data:
                tag, _ = RecipeTag.objects.get_or_create(name=tag_name)
                tag.recipe.add(instance)

        return instance
