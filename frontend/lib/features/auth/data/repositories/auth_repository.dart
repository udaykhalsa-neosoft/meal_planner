import 'package:dio/dio.dart';
import 'package:frontend/core/error/failures.dart';
import 'package:frontend/core/network/dio_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepository {
  final DioClient _dioClient = DioClient();

  Future<void> login(String email, String password) async {
    try {
      final response = await _dioClient.dio.post(
        'users/login/',
        data: {'email': email, 'password': password},
      );
      final data = response.data['data'];
      final token = data['token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', token);
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to log in');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  Future<void> register(
    String email,
    String password,
    String phoneNumber,
  ) async {
    try {
      await _dioClient.dio.post(
        'users/register/',
        data: {
          'email': email,
          'password': password,
          'phone_number': phoneNumber,
        },
      );
    } on DioException catch (e) {
      throw ServerFailure(e.error?.toString() ?? 'Failed to register');
    } catch (e) {
      throw const ServerFailure('An unexpected error occurred');
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }
}
