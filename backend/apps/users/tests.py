from core.test_utils import BaseAPITestCase
from django.contrib.auth import get_user_model
from django.urls import reverse

User = get_user_model()

class JWTAuthenticationTestCase(BaseAPITestCase):
    def setUp(self):
        # BaseAPITestCase already sets up self.client using SchemaEnforcingClient
        self.user = User.objects.create_user(email='auth@test.com', password='password123', phone_number='0987654321')
        
    def test_unauthenticated_request_blocked(self):
        # The meal plans endpoint is protected
        response = self.client.get('/api/mealplans/')
        self.assertIn(response.status_code, [401, 403])
        
    def test_authenticated_request_allowed(self):
        # Login to get JWT
        login_response = self.client.post('/api/users/login/', {
            'email': 'auth@test.com',
            'password': 'password123'
        }, format='json')
        
        self.assertEqual(login_response.status_code, 200)
        token = login_response.data['data']['token']
        
        # Access protected endpoint with token
        self.client.credentials(HTTP_AUTHORIZATION='Bearer ' + token)
        response = self.client.get('/api/mealplans/')
        self.assertEqual(response.status_code, 200)

    def test_invalid_login_rejected(self):
        response = self.client.post('/api/users/login/', {
            'email': 'auth@test.com',
            'password': 'wrongpassword'
        }, format='json')
        self.assertEqual(response.status_code, 401)
        self.assertFalse(response.data['success'])

    def test_password_hashing(self):
        user = User.objects.get(email='auth@test.com')
        self.assertNotEqual(user.password, 'password123')
        self.assertTrue(user.check_password('password123'))
