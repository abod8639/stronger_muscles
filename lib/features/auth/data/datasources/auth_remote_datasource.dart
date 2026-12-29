import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:stronger_muscles/core/config/api_config.dart';
import 'package:stronger_muscles/core/errors/exceptions.dart';
import 'package:stronger_muscles/core/errors/failures.dart';
import 'package:stronger_muscles/core/services/api_service.dart';
import 'package:stronger_muscles/features/auth/data/models/user_model.dart';

/// Top-level compute isolate parser to prevent UI thread stuttering during JSON parsing.
UserModel parseUserFromResponse(dynamic rawData) {
  if (rawData == null) {
    throw const ParsingException(message: 'لم يتم استلام أية بيانات من الخادم');
  }

  Map<String, dynamic> dataMap;
  if (rawData is String) {
    try {
      final decoded = jsonDecode(rawData);
      if (decoded is Map<String, dynamic>) {
        dataMap = decoded;
      } else if (decoded is Map) {
        dataMap = Map<String, dynamic>.from(decoded);
      } else {
        throw const ParsingException(message: 'هيكل الاستجابة غير صالح');
      }
    } catch (e) {
      if (e is ParsingException) rethrow;
      throw ParsingException(
        message: 'فشل في تحليل صيغة JSON المستلمة',
        originalError: e,
      );
    }
  } else if (rawData is Map<String, dynamic>) {
    dataMap = rawData;
  } else if (rawData is Map) {
    dataMap = Map<String, dynamic>.from(rawData);
  } else {
    throw const ParsingException(message: 'نوع استجابة الخادم غير متوقع');
  }

  // Check explicit API error status
  final status = dataMap['status']?.toString().toLowerCase();
  if (status == 'error' || status == 'fail') {
    final msg = dataMap['message']?.toString() ?? 'فشلت عملية المصادقة';
    throw AuthException(message: msg);
  }

  // Safe extraction of nested user object
  final dynamic rawUser = dataMap['user'] ?? dataMap['data'];
  final Map<String, dynamic> userMap = rawUser is Map
      ? Map<String, dynamic>.from(rawUser)
      : Map<String, dynamic>.from(dataMap);

  // Safe token extraction
  final String? token =
      (dataMap['token'] ?? dataMap['access_token'] ?? userMap['token'])
          ?.toString();
  if (token != null && token.isNotEmpty) {
    userMap['token'] = token;
  }

  return UserModel.fromJson(userMap);
}

/// Abstract contract for remote authentication data source.
abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  });

  Future<UserModel> googleSignIn();

  Future<UserModel?> getCurrentUser();

  Future<UserModel> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? photoUrl,
    String? preferredLanguage,
    bool? notificationsEnabled,
  });

  Future<void> logout();
}

/// Production implementation of [AuthRemoteDataSource] utilizing [ApiService] and [Dio].
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  static Future<void>? _sharedGoogleInitFuture;

  final ApiService _apiService;
  final GoogleSignIn? _googleSignInInstance;
  final Duration _authTimeout;
  Future<void>? _instanceGoogleInitFuture;

  AuthRemoteDataSourceImpl({
    required ApiService apiService,
    GoogleSignIn? googleSignIn,
    Duration authTimeout = const Duration(seconds: 15),
  }) : _apiService = apiService,
       _googleSignInInstance = googleSignIn,
       _authTimeout = authTimeout;

  GoogleSignIn get _googleSignIn =>
      _googleSignInInstance ?? GoogleSignIn.instance;

  Future<void> _ensureGoogleSignInInitialized() async {
    final bool useShared = _googleSignInInstance == null;
    Future<void>? existing = useShared
        ? _sharedGoogleInitFuture
        : _instanceGoogleInitFuture;

    if (existing == null) {
      final initFuture = _googleSignIn.initialize();
      if (useShared) {
        _sharedGoogleInitFuture = initFuture;
      } else {
        _instanceGoogleInitFuture = initFuture;
      }
      existing = initFuture;
    }

    try {
      await existing;
    } catch (_) {
      if (useShared) {
        _sharedGoogleInitFuture = null;
      } else {
        _instanceGoogleInitFuture = null;
      }
      rethrow;
    }
  }

  String _mapGoogleSignInException(GoogleSignInException e) {
    if (kDebugMode) {
      debugPrint(
        'GoogleSignInException: code=${e.code}, description=${e.description}, details=${e.details}',
      );
    }

    return switch (e.code) {
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError =>
        'تعذر تهيئة تسجيل الدخول باستخدام Google. يرجى التحقق من إعدادات التطبيق في Firebase (SHA-1).',
      GoogleSignInExceptionCode.interrupted =>
        'تمت مقاطعة عملية تسجيل الدخول باستخدام Google، يرجى المحاولة مرة أخرى.',
      GoogleSignInExceptionCode.uiUnavailable =>
        'تعذر عرض نافذة اختيار حساب Google حالياً، يرجى إعادة المحاولة.',
      _ => 'فشلت عملية تسجيل الدخول باستخدام Google، يرجى المحاولة مرة أخرى.',
    };
  }

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      ApiConfig.login,
      data: {'email': email, 'password': password},
      timeout: _authTimeout,
    );

    return parseUserFromResponse(response.data);
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      ApiConfig.register,
      data: {'name': name, 'email': email, 'password': password},
      timeout: _authTimeout,
    );

    return parseUserFromResponse(response.data);
  }

  @override
  Future<UserModel> googleSignIn() async {
    try {
      await _ensureGoogleSignInInitialized();

      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      final String trimmedName = googleUser.displayName?.trim() ?? '';
      final String displayName = trimmedName.isNotEmpty
          ? trimmedName
          : googleUser.email.split('@').first;

      final response = await _apiService.post(
        ApiConfig.googleSignIn,
        data: {
          'email': googleUser.email,
          'name': displayName,
          'photo_url': googleUser.photoUrl,
        },
        timeout: _authTimeout,
      );

      return parseUserFromResponse(response.data);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        if (kDebugMode) {
          debugPrint(
            'GoogleSignIn canceled (description=${e.description}, details=${e.details})',
          );
        }
        throw const CancelAppException(
          message: 'تم إلغاء تسجيل الدخول باستخدام Google',
        );
      }
      throw AuthException(message: _mapGoogleSignInException(e));
    } on Failure {
      rethrow;
    } on CancelAppException {
      rethrow;
    } on DioException {
      rethrow;
    } on AuthException {
      rethrow;
    } on ParsingException {
      rethrow;
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } on TimeoutAppException {
      rethrow;
    } on ValidationException {
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Unexpected GoogleSignIn error: $e');
      }
      throw const AuthException(
        message: 'فشلت عملية تسجيل الدخول باستخدام Google، يرجى المحاولة مرة أخرى.',
      );
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final response = await _apiService.get(
      ApiConfig.customerProfile,
      timeout: _authTimeout,
    );

    return parseUserFromResponse(response.data);
  }

  @override
  Future<UserModel> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? photoUrl,
    String? preferredLanguage,
    bool? notificationsEnabled,
  }) async {
    final response = await _apiService.post(
      ApiConfig.updateProfileRoute,
      data: {
        'name': name,
        'email': email,
        'phone': phone,
        'photoUrl': photoUrl,
        'preferredLanguage': preferredLanguage,
        'notificationsEnabled': notificationsEnabled,
      },
      timeout: _authTimeout,
    );

    return parseUserFromResponse(response.data);
  }

  @override
  Future<void> logout() async {
    await _apiService.post(
      ApiConfig.logout,
      timeout: const Duration(seconds: 10),
    );
  }
}
