import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:stronger_muscles/core/errors/errors.dart';
import 'package:stronger_muscles/core/services/api_service.dart';
import 'package:stronger_muscles/core/services/push_notification_service.dart';
import 'package:stronger_muscles/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:stronger_muscles/features/auth/domain/entities/user_entity.dart';
import 'package:stronger_muscles/features/auth/domain/repositories/auth_repository.dart';
import 'package:stronger_muscles/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:stronger_muscles/features/auth/domain/usecases/google_sign_in_usecase.dart';
import 'package:stronger_muscles/features/auth/domain/usecases/login_usecase.dart';
import 'package:stronger_muscles/features/auth/domain/usecases/register_usecase.dart';
import 'package:stronger_muscles/features/auth/presentation/controllers/auth_controller.dart';

class FakeApiService implements ApiService {
  Map<String, dynamic>? lastPostData;
  String? lastPostPath;
  Object? errorToThrow;
  Response<dynamic>? nextResponse;

  @override
  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Duration? timeout,
  }) async {
    lastPostPath = path;
    lastPostData = data is Map<String, dynamic> ? data : null;
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return nextResponse ??
        Response<dynamic>(
          requestOptions: RequestOptions(path: path),
          statusCode: 200,
          data: {
            'status': 'success',
            'access_token': 'tok-123',
            'user': {'id': 1, 'name': 'Test User', 'email': 'test@example.com'},
          },
        );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeGoogleSignInAccount implements GoogleSignInAccount {
  @override
  final String email;
  @override
  final String? displayName;
  @override
  final String? photoUrl;
  @override
  final String id;

  FakeGoogleSignInAccount({
    required this.email,
    this.displayName,
    this.photoUrl,
    this.id = 'google-123',
  });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeGoogleSignIn implements GoogleSignIn {
  int initCalls = 0;
  bool failNextInit = false;
  Object? authenticateError;
  GoogleSignInAccount? account;

  @override
  Future<void> initialize({
    String? clientId,
    String? serverClientId,
    String? nonce,
    String? hostedDomain,
  }) async {
    initCalls++;
    if (failNextInit) {
      failNextInit = false;
      throw StateError('transient init error');
    }
  }

  @override
  Future<GoogleSignInAccount> authenticate({
    List<String> scopeHint = const <String>[],
  }) async {
    if (authenticateError != null) {
      throw authenticateError!;
    }
    return account ??
        FakeGoogleSignInAccount(
          email: 'athlete@example.com',
          displayName: 'Athlete Name',
          photoUrl: 'https://example.com/photo.jpg',
        );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakePushNotificationService implements PushNotificationService {
  int syncCalls = 0;

  @override
  Future<bool> syncDeviceToken() async {
    syncCalls++;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class ControllableAuthRepository implements AuthRepository {
  Completer<Either<Failure, UserEntity>>? pendingLogin;
  Completer<Either<Failure, UserEntity>>? pendingGoogle;
  int loginCalls = 0;
  int googleCalls = 0;
  Failure? googleFailure;

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async =>
      const Right(null);

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) {
    loginCalls++;
    if (pendingLogin != null) {
      return pendingLogin!.future;
    }
    return Future.value(
      Right(UserEntity(id: 1, email: email, name: 'User', token: 't')),
    );
  }

  @override
  Future<Either<Failure, UserEntity>> googleSignIn() {
    googleCalls++;
    if (pendingGoogle != null) {
      return pendingGoogle!.future;
    }
    if (googleFailure != null) {
      return Future.value(Left(googleFailure!));
    }
    return Future.value(
      const Right(
        UserEntity(id: 2, email: 'g@example.com', name: 'G', token: 't'),
      ),
    );
  }

  @override
  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> logout() => throw UnimplementedError();

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? photoUrl,
  }) => throw UnimplementedError();
}

void main() {
  group('AuthRemoteDataSourceImpl.googleSignIn', () {
    test('initializes GoogleSignIn only once across repeated calls', () async {
      final api = FakeApiService();
      final google = FakeGoogleSignIn();
      final dataSource = AuthRemoteDataSourceImpl(
        apiService: api,
        googleSignIn: google,
      );

      await dataSource.googleSignIn();
      await dataSource.googleSignIn();

      expect(google.initCalls, 1);
    });

    test('retries initialize after a transient failure', () async {
      final api = FakeApiService();
      final google = FakeGoogleSignIn()..failNextInit = true;
      final dataSource = AuthRemoteDataSourceImpl(
        apiService: api,
        googleSignIn: google,
      );

      await expectLater(dataSource.googleSignIn(), throwsA(isA<AuthException>()));
      final user = await dataSource.googleSignIn();

      expect(google.initCalls, 2);
      expect(user.token, 'tok-123');
    });

    test('maps canceled GoogleSignInException to CancelAppException', () async {
      final api = FakeApiService();
      final google = FakeGoogleSignIn()
        ..authenticateError = const GoogleSignInException(
          code: GoogleSignInExceptionCode.canceled,
          description: 'User canceled',
        );
      final dataSource = AuthRemoteDataSourceImpl(
        apiService: api,
        googleSignIn: google,
      );

      await expectLater(
        dataSource.googleSignIn(),
        throwsA(isA<CancelAppException>()),
      );
    });

    test(
      'maps clientConfigurationError to AuthException mentioning SHA-1',
      () async {
        final api = FakeApiService();
        final google = FakeGoogleSignIn()
          ..authenticateError = const GoogleSignInException(
            code: GoogleSignInExceptionCode.clientConfigurationError,
            description: 'misconfigured',
          );
        final dataSource = AuthRemoteDataSourceImpl(
          apiService: api,
          googleSignIn: google,
        );

        await expectLater(
          dataSource.googleSignIn(),
          throwsA(
            isA<AuthException>().having(
              (e) => e.message,
              'message',
              contains('SHA-1'),
            ),
          ),
        );
      },
    );

    test('preserves TimeoutFailure from ApiService.post', () async {
      final api = FakeApiService()
        ..errorToThrow = const TimeoutFailure(message: 'timeout');
      final google = FakeGoogleSignIn();
      final dataSource = AuthRemoteDataSourceImpl(
        apiService: api,
        googleSignIn: google,
      );

      await expectLater(
        dataSource.googleSignIn(),
        throwsA(isA<TimeoutFailure>()),
      );
    });

    test('falls back to email prefix when displayName is null or blank', () async {
      final api = FakeApiService();
      final google = FakeGoogleSignIn()
        ..account = FakeGoogleSignInAccount(
          email: 'john.doe@example.com',
          displayName: '   ',
        );
      final dataSource = AuthRemoteDataSourceImpl(
        apiService: api,
        googleSignIn: google,
      );

      await dataSource.googleSignIn();

      expect(api.lastPostData?['name'], 'john.doe');
    });
  });

  group('AuthController', () {
    test('resets to AsyncData(null) instead of error when Google sign-in is canceled', () async {
      final repo = ControllableAuthRepository()
        ..googleFailure = const CancelFailure(message: 'canceled');
      final push = FakePushNotificationService();
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(
            () => AuthController.test(
              getCurrentUserUseCase: GetCurrentUserUseCase(repo),
              googleSignInUseCase: GoogleSignInUseCase(repo),
              loginUseCase: LoginUseCase(repo),
              registerUseCase: RegisterUseCase(repo),
              pushNotificationService: push,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(authControllerProvider.future);
      await container.read(authControllerProvider.notifier).signInWithGoogle();

      final state = container.read(authControllerProvider);
      expect(state.hasError, isFalse);
      expect(state.valueOrNull, isNull);
    });

    test('ignores duplicate concurrent signInWithEmail and signInWithGoogle calls', () async {
      final repo = ControllableAuthRepository()
        ..pendingLogin = Completer<Either<Failure, UserEntity>>()
        ..pendingGoogle = Completer<Either<Failure, UserEntity>>();
      final push = FakePushNotificationService();
      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(
            () => AuthController.test(
              getCurrentUserUseCase: GetCurrentUserUseCase(repo),
              googleSignInUseCase: GoogleSignInUseCase(repo),
              loginUseCase: LoginUseCase(repo),
              registerUseCase: RegisterUseCase(repo),
              pushNotificationService: push,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(authControllerProvider.future);
      final notifier = container.read(authControllerProvider.notifier);

      final first = notifier.signInWithEmail(email: 'a@b.com', password: '123');
      final second = notifier.signInWithEmail(email: 'a@b.com', password: '123');
      final third = notifier.signInWithGoogle();

      expect(repo.loginCalls, 1);
      expect(repo.googleCalls, 0);

      repo.pendingLogin!.complete(
        const Right(UserEntity(id: 1, email: 'a@b.com', name: 'A', token: 't')),
      );
      await Future.wait([first, second, third]);

      expect(push.syncCalls, 1);

      final g1 = notifier.signInWithGoogle();
      final g2 = notifier.signInWithGoogle();
      expect(repo.googleCalls, 1);

      repo.pendingGoogle!.complete(
        const Right(UserEntity(id: 2, email: 'g@b.com', name: 'G', token: 't')),
      );
      await Future.wait([g1, g2]);
      expect(push.syncCalls, 2);
    });
  });
}
