from rest_framework.views import exception_handler
from rest_framework.response import Response

def custom_exception_handler(exc, context):
    # Call REST framework's default exception handler first,
    # to get the standard error response.
    response = exception_handler(exc, context)

    # Now add the HTTP status code to the response.
    if response is not None:
        message = str(exc)
        if isinstance(response.data, dict):
            # Try to extract the most descriptive error
            if 'detail' in response.data:
                message = str(response.data['detail'])
            elif response.data:
                # E.g., validation errors which are dicts of field -> errors
                first_key = list(response.data.keys())[0]
                message = f"{first_key}: {response.data[first_key][0] if isinstance(response.data[first_key], list) else response.data[first_key]}"
        
        custom_data = {
            'success': False,
            'message': message,
            'data': response.data
        }
        response.data = custom_data

    return response
