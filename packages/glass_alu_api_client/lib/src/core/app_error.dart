import 'package:dio/dio.dart';

/// Canonical backend error codes matching `src/AppError.rs`.
enum AppErrorCode {
  validationError('VALIDATION_ERROR'),
  invalidOauthRequest('INVALID_OAUTH_REQUEST'),
  paymentExceedsBalance('PAYMENT_EXCEEDS_BALANCE'),
  unauthorized('UNAUTHORIZED'),
  forbidden('FORBIDDEN'),
  notFound('NOT_FOUND'),
  conflict('CONFLICT'),
  internalError('INTERNAL_ERROR'),
  accountLocked('ACCOUNT_LOCKED'),
  accountInactive('ACCOUNT_INACTIVE'),
  invalidCredentials('INVALID_CREDENTIALS'),
  tokenExpired('TOKEN_EXPIRED'),
  tokenInvalid('TOKEN_INVALID'),
  tokenReuseDetected('TOKEN_REUSE_DETECTED'),
  rateLimited('RATE_LIMITED'),
  insufficientStock('INSUFFICIENT_STOCK'),
  invalidStateTransition('INVALID_STATE_TRANSITION'),
  optimizationInfeasible('OPTIMIZATION_INFEASIBLE'),
  creditLimitExceeded('CREDIT_LIMIT_EXCEEDED'),
  threeWayMatchFailed('THREE_WAY_MATCH_FAILED'),
  databaseError('DATABASE_ERROR'),
  serviceUnavailable('SERVICE_UNAVAILABLE'),
  networkOffline('NETWORK_OFFLINE'),
  unknown('UNKNOWN');

  final String value;
  const AppErrorCode(this.value);

  static AppErrorCode fromString(String? raw) {
    if (raw == null) return AppErrorCode.unknown;
    for (final code in AppErrorCode.values) {
      if (code.value == raw.toUpperCase()) return code;
    }
    return AppErrorCode.unknown;
  }
}

class FieldErrorDetail {
  final String? field;
  final String message;

  const FieldErrorDetail({this.field, required this.message});

  factory FieldErrorDetail.fromJson(Map<String, dynamic> json) {
    return FieldErrorDetail(
      field: json['field'] as String?,
      message: (json['message'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() => {
        if (field != null) 'field': field,
        'message': message,
      };
}

/// Typed exception thrown by [GlassAluApiClient] whenever an API call fails.
class ApiException implements Exception {
  final int? statusCode;
  final AppErrorCode code;
  final String message;
  final List<FieldErrorDetail> errors;
  final bool isOfflineQueued;

  const ApiException({
    this.statusCode,
    required this.code,
    required this.message,
    this.errors = const [],
    this.isOfflineQueued = false,
  });

  factory ApiException.fromDioException(DioException err) {
    if (err.error is ApiException) {
      return err.error as ApiException;
    }

    final response = err.response;
    final status = response?.statusCode;
    final data = response?.data;

    if (data is Map<String, dynamic>) {
      // Standard `{ "success": false, "code": "...", "message": "...", "errors": [] }`
      if (data.containsKey('code') || data.containsKey('message')) {
        final rawErrors = (data['errors'] as List<dynamic>?) ?? const [];
        return ApiException(
          statusCode: status,
          code: AppErrorCode.fromString(data['code'] as String?),
          message: (data['message'] ?? err.message ?? 'API request failed') as String,
          errors: rawErrors
              .whereType<Map<String, dynamic>>()
              .map(FieldErrorDetail.fromJson)
              .toList(),
        );
      }
      // RFC 6749 OAuth2 error `{ "error": "...", "error_description": "..." }`
      if (data.containsKey('error')) {
        final oauthErr = data['error'] as String?;
        final desc = (data['error_description'] ?? oauthErr ?? 'OAuth error') as String;
        final mappedCode = switch (oauthErr) {
          'invalid_token' => AppErrorCode.tokenInvalid,
          'account_locked' => AppErrorCode.accountLocked,
          'insufficient_scope' => AppErrorCode.forbidden,
          'rate_limit_exceeded' => AppErrorCode.rateLimited,
          'invalid_request' => AppErrorCode.validationError,
          _ => AppErrorCode.unauthorized,
        };
        return ApiException(
          statusCode: status,
          code: mappedCode,
          message: desc,
        );
      }
    }

    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return ApiException(
        statusCode: status,
        code: AppErrorCode.networkOffline,
        message: 'Network unreachable or request timed out.',
      );
    }

    return ApiException(
      statusCode: status,
      code: status == 401
          ? AppErrorCode.unauthorized
          : status == 403
              ? AppErrorCode.forbidden
              : status == 404
                  ? AppErrorCode.notFound
                  : AppErrorCode.internalError,
      message: err.message ?? 'Unexpected network error',
    );
  }

  @override
  String toString() => 'ApiException(${code.value}, status=$statusCode): $message';
}
