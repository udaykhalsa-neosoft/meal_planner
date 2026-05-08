import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  late Dio dio;

  factory DioClient() {
    return _instance;
  }

  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'http://127.0.0.1:8000/api/',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('jwt_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          // Enforcing backend schema: {'success': bool, 'message': str, 'data': dynamic}
          final data = response.data;
          if (data is Map<String, dynamic>) {
            if (data['success'] == false) {
              return handler.reject(
                DioException(
                  requestOptions: response.requestOptions,
                  response: response,
                  error: data['message'] ?? 'An unknown server error occurred',
                ),
              );
            }
          }
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          String errorMessage = 'A network error occurred';
          if (e.response != null && e.response?.data is Map<String, dynamic>) {
            errorMessage =
                e.response?.data['message'] ??
                e.error?.toString() ??
                errorMessage;
          } else if (e.error != null) {
            errorMessage = e.error.toString();
          }

          final customException = DioException(
            requestOptions: e.requestOptions,
            response: e.response,
            error: errorMessage,
            type: e.type,
          );

          return handler.next(customException);
        },
      ),
    );
  }
}
