import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/core/error/failures.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_event.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_state.dart';

import '../../../../mocks/mocks.dart';

void main() {
  late AuthBloc authBloc;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    authBloc = AuthBloc(mockAuthRepository);
  });

  tearDown(() {
    authBloc.close();
  });

  group('AuthBloc - KPI Validation', () {
    const tEmail = 'test@example.com';
    const tPassword = 'password123';

    test('initial state should be AuthInitial', () {
      expect(authBloc.state, equals(AuthInitial()));
    });

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthSuccess] when login is successful',
      build: () {
        when(() => mockAuthRepository.login(any(), any()))
            .thenAnswer((_) async => {});
        return authBloc;
      },
      act: (bloc) => bloc.add(const LoginRequested(tEmail, tPassword)),
      expect: () => [
        AuthLoading(),
        AuthSuccess(),
      ],
      verify: (_) {
        verify(() => mockAuthRepository.login(tEmail, tPassword)).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthError] when login fails (KPI 3)',
      build: () {
        when(() => mockAuthRepository.login(any(), any()))
            .thenThrow(const ServerFailure('Invalid credentials'));
        return authBloc;
      },
      act: (bloc) => bloc.add(const LoginRequested(tEmail, tPassword)),
      expect: () => [
        AuthLoading(),
        const AuthError('Invalid credentials'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthRegistered] when registration is successful',
      build: () {
        when(() => mockAuthRepository.register(any(), any(), any()))
            .thenAnswer((_) async => {});
        return authBloc;
      },
      act: (bloc) => bloc.add(const RegisterRequested(
        tEmail,
        tPassword,
        '1234567890',
      )),
      expect: () => [
        AuthLoading(),
        AuthRegistered(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthInitial] when logout is requested (KPI 5)',
      build: () {
        when(() => mockAuthRepository.logout()).thenAnswer((_) async => {});
        return authBloc;
      },
      act: (bloc) => bloc.add(LogoutRequested()),
      expect: () => [
        AuthInitial(),
      ],
    );
  });
}
