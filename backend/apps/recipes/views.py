from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from rest_framework.permissions import IsAuthenticated, AllowAny
from apps.recipes.models import Recipe, RecipeTag, RecipeIngredient
from apps.recipes.serializers import RecipeSerializer, RecipeCreateSerializer, RecipeTagSerializer, RecipeIngredientSerializer
from django.db.models import Q

class RecipeListView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        query = request.query_params.get('q', None)
        tags = request.query_params.get('tags', None)
        sort_by = request.query_params.get('sort', None)
        
        recipes = Recipe.objects.filter(Q(user=request.user) | Q(is_public=True))
        
        if query:
            recipes = recipes.filter(
                Q(name__icontains=query) |
                Q(ingredients__name__icontains=query) |
                Q(tags__name__icontains=query)
            ).distinct()
            
        if tags:
            tag_list = tags.split(',')
            recipes = recipes.filter(tags__name__in=tag_list).distinct()
            
        # Enhanced sorting support
        allowed_sorts = [
            'prep_time_minutes', '-prep_time_minutes', 
            'calories', '-calories', 
            'name', '-name',
            'protein_g', '-protein_g',
            'carbs_g', '-carbs_g',
            'fat_g', '-fat_g',
            'created_at', '-created_at'
        ]
        
        if sort_by in allowed_sorts:
            recipes = recipes.order_by(sort_by)
        else:
            # Default vibes: Newest first
            recipes = recipes.order_by('-created_at')
            
        serializer = RecipeSerializer(recipes, many=True)
        return Response({
            'success': True,
            'message': 'Recipes retrieved successfully',
            'data': serializer.data
        }, status=status.HTTP_200_OK)

    def post(self, request):
        serializer = RecipeCreateSerializer(data=request.data)
        if serializer.is_valid():
            recipe = serializer.save(user=request.user)
            return Response({
                'success': True,
                'message': 'Recipe created successfully',
                'data': RecipeSerializer(recipe).data
            }, status=status.HTTP_201_CREATED)
        return Response({
            'success': False,
            'message': 'Failed to create recipe',
            'data': serializer.errors
        }, status=status.HTTP_400_BAD_REQUEST)

class RecipeDetailView(APIView):
    permission_classes = [IsAuthenticated]

    def get_object(self, pk, user):
        try:
            recipe = Recipe.objects.get(pk=pk)
            if recipe.user == user or recipe.is_public:
                return recipe
            return None
        except Recipe.DoesNotExist:
            return None

    def get(self, request, pk):
        recipe = self.get_object(pk, request.user)
        if not recipe:
            return Response({'success': False, 'message': 'Recipe not found', 'data': None}, status=status.HTTP_404_NOT_FOUND)
            
        serializer = RecipeSerializer(recipe)
        return Response({
            'success': True,
            'message': 'Recipe retrieved successfully',
            'data': serializer.data
        }, status=status.HTTP_200_OK)

    def delete(self, request, pk):
        recipe = self.get_object(pk, request.user)
        if not recipe or recipe.user != request.user:
            return Response({'success': False, 'message': 'Recipe not found or permission denied', 'data': None}, status=status.HTTP_404_NOT_FOUND)
            
        recipe.delete()
        return Response({
            'success': True,
            'message': 'Recipe deleted successfully',
            'data': None
        }, status=status.HTTP_200_OK)

    def put(self, request, pk):
        recipe = self.get_object(pk, request.user)
        if not recipe or recipe.user != request.user:
            return Response({'success': False, 'message': 'Recipe not found or permission denied', 'data': None}, status=status.HTTP_404_NOT_FOUND)
            
        serializer = RecipeCreateSerializer(recipe, data=request.data, partial=True)
        if serializer.is_valid():
            recipe = serializer.save()
            return Response({
                'success': True,
                'message': 'Recipe updated successfully',
                'data': RecipeSerializer(recipe).data
            }, status=status.HTTP_200_OK)
        return Response({
            'success': False,
            'message': 'Failed to update recipe',
            'data': serializer.errors
        }, status=status.HTTP_400_BAD_REQUEST)

class RecipeTagListView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        tags = RecipeTag.objects.all()
        serializer = RecipeTagSerializer(tags, many=True)
        return Response({
            'success': True,
            'message': 'Tags retrieved successfully',
            'data': serializer.data
        }, status=status.HTTP_200_OK)

class IngredientSuggestionView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        # Fetch unique ingredient names from both RecipeIngredient and GroceryItem
        # This provides a comprehensive list of system-wide ingredients
        from apps.groceries.models import GroceryItem
        
        recipe_ingredients = RecipeIngredient.objects.values('name', 'unit', 'category').distinct()
        grocery_ingredients = GroceryItem.objects.values('name', 'unit', 'category').distinct()
        
        # Merge and unique by name
        seen_names = set()
        suggestions = []
        
        for item in list(recipe_ingredients) + list(grocery_ingredients):
            if item['name'].lower() not in seen_names:
                seen_names.add(item['name'].lower())
                suggestions.append({
                    'name': item['name'],
                    'unit': item['unit'],
                    'category': item['category']
                })
        
        return Response({
            'success': True,
            'message': 'Ingredient suggestions retrieved',
            'data': suggestions
        }, status=status.HTTP_200_OK)

class RecipeShareView(APIView):
    permission_classes = [AllowAny]

    def get(self, request, uuid):
        try:
            recipe = Recipe.objects.get(share_token=uuid)
            serializer = RecipeSerializer(recipe)
            return Response({
                'success': True,
                'message': 'Shared recipe retrieved',
                'data': serializer.data
            }, status=status.HTTP_200_OK)
        except Recipe.DoesNotExist:
            return Response({
                'success': False,
                'message': 'Recipe not found',
                'data': None
            }, status=status.HTTP_404_NOT_FOUND)
