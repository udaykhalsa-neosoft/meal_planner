from core.test_utils import BaseAPITestCase
from django.contrib.auth import get_user_model
from django.urls import reverse
from rest_framework import status
from apps.recipes.models import Recipe

User = get_user_model()

class RecipeValidationTests(BaseAPITestCase):
    def setUp(self):
        self.user = User.objects.create_user(email='chef@test.com', password='password123')
        self.client.force_authenticate(user=self.user)

    def test_recipe_creation_success(self):
        url = reverse('recipe-list')
        data = {
            'name': 'Test Recipe',
            'instructions': 'Do nothing',
            'prep_time_minutes': 10,
            'calories': 100
        }
        response = self.client.post(url, data, format='json')
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertTrue(response.data['success'])
        self.assertEqual(Recipe.objects.count(), 1)

    def test_recipe_missing_required_fields(self):
        url = reverse('recipe-list')
        # Missing 'name' which is required
        data = {
            'instructions': 'Do nothing',
            'prep_time_minutes': 10
        }
        response = self.client.post(url, data, format='json')
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertFalse(response.data['success'])
        # The schema enforcer will verify success, message, and data keys exist.
        # Check that error details are in 'data'
        self.assertIn('name', response.data['data'])

    def test_recipe_invalid_macro_format(self):
        url = reverse('recipe-list')
        data = {
            'name': 'Invalid Recipe',
            'instructions': 'Do nothing',
            'prep_time_minutes': 'ten', # Invalid type
        }
        response = self.client.post(url, data, format='json')
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertFalse(response.data['success'])
        self.assertIn('prep_time_minutes', response.data['data'])
