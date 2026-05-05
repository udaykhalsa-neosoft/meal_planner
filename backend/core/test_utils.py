from rest_framework.test import APITestCase, APIClient

class SchemaEnforcingClient(APIClient):
    """
    A custom test client that intercepts all requests and asserts that
    any JSON response returned matches the master KPI schema:
    {'success': bool, 'message': str, 'data': ...}
    """
    def request(self, **kwargs):
        response = super().request(**kwargs)
        
        # Only enforce schema on JSON API responses
        if hasattr(response, 'accepted_media_type') and response.accepted_media_type == 'application/json':
            # Skip enforcement if it's a 404 from the router (Not Found) without data,
            # though our API should ideally return JSON for 404s too.
            if hasattr(response, 'data') and isinstance(response.data, dict):
                data = response.data
                # We use assert so it fails the test automatically if missing
                assert 'success' in data, f"Schema Violation: Missing 'success' key. Response: {data}"
                assert 'message' in data, f"Schema Violation: Missing 'message' key. Response: {data}"
                assert 'data' in data, f"Schema Violation: Missing 'data' key. Response: {data}"
        
        return response

class BaseAPITestCase(APITestCase):
    """
    All backend test cases should inherit from this base class
    to automatically enforce the API schema contract on all requests.
    """
    client_class = SchemaEnforcingClient
