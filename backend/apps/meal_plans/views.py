from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from rest_framework.permissions import IsAuthenticated, AllowAny
from apps.meal_plans.models import MealPlan, MealPlanItem
from apps.meal_plans.serializers import (
    MealPlanSerializer, MealPlanCreateSerializer, MealPlanItemSerializer, MealPlanItemCreateSerializer
)

class MealPlanListView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        plans = MealPlan.objects.filter(user=request.user).order_by('-week_start_date')
        serializer = MealPlanSerializer(plans, many=True)
        return Response({
            'success': True,
            'message': 'Meal plans retrieved successfully',
            'data': serializer.data
        }, status=status.HTTP_200_OK)

    def post(self, request):
        serializer = MealPlanCreateSerializer(data=request.data)
        if serializer.is_valid():
            plan, created = MealPlan.objects.get_or_create(
                user=request.user,
                week_start_date=serializer.validated_data['week_start_date']
            )
            return Response({
                'success': True,
                'message': 'Meal plan ready',
                'data': MealPlanSerializer(plan).data
            }, status=status.HTTP_201_CREATED)
        return Response({
            'success': False,
            'message': 'Invalid input',
            'data': serializer.errors
        }, status=status.HTTP_400_BAD_REQUEST)

class MealPlanItemView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = MealPlanItemCreateSerializer(data=request.data)
        if serializer.is_valid():
            meal_plan = serializer.validated_data['meal_plan']
            if meal_plan.user != request.user:
                return Response({'success': False, 'message': 'Permission denied', 'data': None}, status=status.HTTP_403_FORBIDDEN)
            item = serializer.save()
            return Response({
                'success': True,
                'message': 'Item added successfully',
                'data': MealPlanItemSerializer(item).data
            }, status=status.HTTP_201_CREATED)
        return Response({
            'success': False,
            'message': 'Failed to add item',
            'data': serializer.errors
        }, status=status.HTTP_400_BAD_REQUEST)

    def delete(self, request, pk):
        try:
            item = MealPlanItem.objects.get(pk=pk)
            if item.meal_plan.user != request.user:
                return Response({'success': False, 'message': 'Permission denied', 'data': None}, status=status.HTTP_403_FORBIDDEN)
            item.delete()
            return Response({'success': True, 'message': 'Item deleted', 'data': None}, status=status.HTTP_200_OK)
        except MealPlanItem.DoesNotExist:
            return Response({'success': False, 'message': 'Not found', 'data': None}, status=status.HTTP_404_NOT_FOUND)

class MealPlanCopyView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):
        source_date = request.data.get('source_week_date')
        target_date = request.data.get('target_week_date')
        if not source_date or not target_date:
            return Response({'success': False, 'message': 'source_week_date and target_week_date required', 'data': None}, status=status.HTTP_400_BAD_REQUEST)

        try:
            source_plan = MealPlan.objects.get(user=request.user, week_start_date=source_date)
            target_plan, _ = MealPlan.objects.get_or_create(user=request.user, week_start_date=target_date)
            
            target_plan.items.all().delete()

            for item in source_plan.items.all():
                MealPlanItem.objects.create(
                    meal_plan=target_plan,
                    recipe=item.recipe,
                    day_of_week=item.day_of_week,
                    meal_type=item.meal_type
                )
            
            return Response({
                'success': True,
                'message': 'Plan copied successfully',
                'data': MealPlanSerializer(target_plan).data
            }, status=status.HTTP_200_OK)
        except MealPlan.DoesNotExist:
            return Response({'success': False, 'message': 'Source plan not found', 'data': None}, status=status.HTTP_404_NOT_FOUND)

class MealPlanShareView(APIView):
    permission_classes = [AllowAny]

    def get(self, request, uuid):
        try:
            plan = MealPlan.objects.get(share_token=uuid)
            return Response({
                'success': True,
                'message': 'Shared meal plan retrieved',
                'data': MealPlanSerializer(plan).data
            }, status=status.HTTP_200_OK)
        except MealPlan.DoesNotExist:
            return Response({'success': False, 'message': 'Plan not found', 'data': None}, status=status.HTTP_404_NOT_FOUND)

class MealPlanNutritionView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        week_start_date = request.query_params.get('week_start_date')
        if not week_start_date:
            return Response({'success': False, 'message': 'week_start_date required', 'data': None}, status=status.HTTP_400_BAD_REQUEST)
        
        try:
            plan = MealPlan.objects.get(user=request.user, week_start_date=week_start_date)
            return Response({
                'success': True,
                'message': 'Nutrition data retrieved',
                'data': plan.weekly_nutrition
            }, status=status.HTTP_200_OK)
        except MealPlan.DoesNotExist:
            # If no plan exists, return zero nutrition
            return Response({
                'success': True,
                'message': 'No plan found for this week',
                'data': {'calories': 0, 'protein_g': 0.0, 'carbs_g': 0.0, 'fat_g': 0.0}
            }, status=status.HTTP_200_OK)
