import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

/// Maps [ApiException] and `AppErrorCode` from `glass_alu_api_client` to
/// [AppSnackSeverity] and actionable user-facing details.
abstract final class ApiErrorMapper {
  static (AppSnackSeverity severity, String message, Map<String, String> fieldErrors)
      map(Object error) {
    if (error is ApiException) {
      final fieldErrors = <String, String>{};
      for (final fe in error.errors) {
        if (fe.field != null) {
          fieldErrors[fe.field!] = fe.message;
        }
      }
      final severity = switch (error.code) {
        AppErrorCode.validationError => AppSnackSeverity.warning,
        AppErrorCode.forbidden => AppSnackSeverity.error,
        AppErrorCode.notFound => AppSnackSeverity.warning,
        AppErrorCode.conflict ||
        AppErrorCode.invalidStateTransition ||
        AppErrorCode.insufficientStock =>
          AppSnackSeverity.warning,
        AppErrorCode.accountLocked ||
        AppErrorCode.accountInactive ||
        AppErrorCode.tokenReuseDetected =>
          AppSnackSeverity.critical,
        AppErrorCode.rateLimited => AppSnackSeverity.warning,
        _ => AppSnackSeverity.error,
      };
      return (severity, error.message, fieldErrors);
    }
    return (AppSnackSeverity.error, error.toString(), const {});
  }
}
