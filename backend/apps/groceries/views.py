from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from rest_framework.permissions import IsAuthenticated
from apps.groceries.models import GroceryList, GroceryItem
from apps.groceries.serializers import GroceryListSerializer, GroceryItemSerializer
from apps.meal_plans.models import MealPlan
from collections import defaultdict

class GroceryGenerateView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):
        meal_plan_id = request.data.get('meal_plan_id')
        week_start_date = request.data.get('week_start_date')
        
        if not meal_plan_id and not week_start_date:
            return Response({'success': False, 'message': 'meal_plan_id or week_start_date required', 'data': None}, status=status.HTTP_400_BAD_REQUEST)

        try:
            if meal_plan_id:
                meal_plan = MealPlan.objects.get(id=meal_plan_id, user=request.user)
            else:
                meal_plan = MealPlan.objects.get(week_start_date=week_start_date, user=request.user)
        except MealPlan.DoesNotExist:
            return Response({'success': False, 'message': 'Meal plan not found', 'data': None}, status=status.HTTP_404_NOT_FOUND)

        grocery_list, _ = GroceryList.objects.get_or_create(
            user=request.user,
            week_start_date=meal_plan.week_start_date
        )
        grocery_list.items.all().delete()

        ingredients_map = {}

        for item in meal_plan.items.all():
            recipe = item.recipe
            for ingredient in recipe.ingredients.all():
                key = (ingredient.name.lower(), ingredient.unit.lower(), ingredient.category.lower())
                if key in ingredients_map:
                    ingredients_map[key] += ingredient.quantity
                else:
                    ingredients_map[key] = ingredient.quantity

        for (name, unit, category), quantity in ingredients_map.items():
            GroceryItem.objects.create(
                grocery_list=grocery_list,
                name=name.title(),
                quantity=quantity,
                unit=unit,
                category=category.title(),
                is_purchased=False
            )

        return Response({
            'success': True,
            'message': 'Grocery list generated successfully',
            'data': GroceryListSerializer(grocery_list).data
        }, status=status.HTTP_201_CREATED)

class GroceryListView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        week_start = request.query_params.get('week_start_date')
        if week_start:
            lists = GroceryList.objects.filter(user=request.user, week_start_date=week_start)
        else:
            lists = GroceryList.objects.filter(user=request.user).order_by('-week_start_date')
            
        serializer = GroceryListSerializer(lists, many=True)
        return Response({
            'success': True,
            'message': 'Grocery lists retrieved',
            'data': serializer.data
        }, status=status.HTTP_200_OK)

class GroceryItemUpdateView(APIView):
    permission_classes = [IsAuthenticated]

    def patch(self, request, pk):
        try:
            item = GroceryItem.objects.get(pk=pk, grocery_list__user=request.user)
            serializer = GroceryItemSerializer(item, data=request.data, partial=True)
            if serializer.is_valid():
                serializer.save()
                return Response({
                    'success': True,
                    'message': 'Grocery item updated',
                    'data': serializer.data
                }, status=status.HTTP_200_OK)
            return Response({'success': False, 'message': 'Invalid data', 'data': serializer.errors}, status=status.HTTP_400_BAD_REQUEST)
        except GroceryItem.DoesNotExist:
            return Response({'success': False, 'message': 'Item not found', 'data': None}, status=status.HTTP_404_NOT_FOUND)

    def delete(self, request, pk):
        try:
            item = GroceryItem.objects.get(pk=pk, grocery_list__user=request.user)
            item.delete()
            return Response({'success': True, 'message': 'Item deleted', 'data': None}, status=status.HTTP_200_OK)
        except GroceryItem.DoesNotExist:
            return Response({'success': False, 'message': 'Item not found', 'data': None}, status=status.HTTP_404_NOT_FOUND)

class GroceryItemCreateView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = GroceryItemSerializer(data=request.data)
        if serializer.is_valid():
            grocery_list = serializer.validated_data['grocery_list']
            if grocery_list.user != request.user:
                return Response({'success': False, 'message': 'Permission denied', 'data': None}, status=status.HTTP_403_FORBIDDEN)
            
            item = serializer.save()
            return Response({
                'success': True,
                'message': 'Item added successfully',
                'data': GroceryItemSerializer(item).data
            }, status=status.HTTP_201_CREATED)
        return Response({'success': False, 'message': 'Invalid input', 'data': serializer.errors}, status=status.HTTP_400_BAD_REQUEST)
