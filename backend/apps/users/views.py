from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from django.contrib.auth import authenticate
from apps.users.serializers import RegisterSerializer, UserSerializer, LoginSerializer
from apps.users.models import User
from django.conf import settings
import jwt
import datetime

class RegisterView(APIView):
    authentication_classes = []

    def post(self, request):
        serializer = RegisterSerializer(data=request.data)
        if serializer.is_valid():
            user = serializer.save()
            return Response({
                'success': True,
                'message': 'User registered successfully',
                'data': UserSerializer(user).data
            }, status=status.HTTP_201_CREATED)
        return Response({
            'success': False,
            'message': 'Registration failed',
            'data': serializer.errors
        }, status=status.HTTP_400_BAD_REQUEST)

class LoginView(APIView):
    authentication_classes = []

    def post(self, request):
        serializer = LoginSerializer(data=request.data)
        if serializer.is_valid():
            email = serializer.validated_data['email']
            password = serializer.validated_data['password']
            
            user = None
            try:
                user_obj = User.objects.get(email=email)
                if user_obj.check_password(password):
                    user = user_obj
            except User.DoesNotExist:
                pass

            if user is not None:
                payload = {
                    'user_id': user.id,
                    'exp': datetime.datetime.utcnow() + datetime.timedelta(days=7),
                    'iat': datetime.datetime.utcnow()
                }
                token = jwt.encode(payload, settings.JWT_SECRET_KEY, algorithm='HS256')
                
                return Response({
                    'success': True,
                    'message': 'Login successful',
                    'data': {
                        'token': token,
                        'user': UserSerializer(user).data
                    }
                }, status=status.HTTP_200_OK)
                
            return Response({
                'success': False,
                'message': 'Invalid credentials',
                'data': None
            }, status=status.HTTP_401_UNAUTHORIZED)
            
        return Response({
            'success': False,
            'message': 'Invalid input',
            'data': serializer.errors
        }, status=status.HTTP_400_BAD_REQUEST)

class LogoutView(APIView):
    def post(self, request):
        return Response({
            'success': True,
            'message': 'Logout successful',
            'data': None
        }, status=status.HTTP_200_OK)
