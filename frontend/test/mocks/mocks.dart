import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/auth/data/repositories/auth_repository.dart';
import 'package:frontend/features/groceries/data/repositories/grocery_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}
class MockGroceryRepository extends Mock implements GroceryRepository {}
