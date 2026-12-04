import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/core/app_feedback.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_spacing.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Severity levels for [AppSnack] color-coded industrial notifications.
enum AppSnackSeverity { info, success, warning, error, critical }

/// Reusable color-coded snackbar utility adhering to `DESIGN.md` / `AppTheme`.
///
/// Always prefer [AppSnack.info], [AppSnack.success], [AppSnack.warning],
/// [AppSnack.error], or [AppSnack.critical] inside a `BlocListener`.
abstract final class AppSnack {
  static void info(BuildContext context, String message) =>
      _show(context, message, AppSnackSeverity.info);

  static void success(BuildContext context, String message) =>
      _show(context, message, AppSnackSeverity.success);

  static void warning(BuildContext context, String message) =>
      _show(context, message, AppSnackSeverity.warning);

  static void error(BuildContext context, String message) =>
      _show(context, message, AppSnackSeverity.error);

  static void critical(BuildContext context, String message) =>
      _show(context, message, AppSnackSeverity.critical);

  static void show(
    BuildContext context,
    String message,
    AppSnackSeverity severity,
  ) =>
      _show(context, message, severity);

  static void _show(
    BuildContext context,
    String message,
    AppSnackSeverity severity,
  ) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final resolvedMessage = AppFeedback.resolve(context, message);

    final type = context.type;
    final radii = context.radii;
    final space = context.space;

    final (Color accent, Color bg, IconData icon) = switch (severity) {
      AppSnackSeverity.info => (
          AppPalette.primaryContainer,
          AppPalette.chromePanel,
          Icons.info_outline,
        ),
      AppSnackSeverity.success => (
          AppPalette.statusAvailable,
          AppPalette.chromePanel,
          Icons.check_circle_outline,
        ),
      AppSnackSeverity.warning => (
          AppPalette.statusWarning,
          AppPalette.chromePanel,
          Icons.warning_amber_rounded,
        ),
      AppSnackSeverity.error => (
          AppPalette.error,
          AppPalette.chromePanel,
          Icons.error_outline,
        ),
      AppSnackSeverity.critical => (
          AppPalette.statusOccupied,
          AppPalette.errorContainer,
          Icons.gpp_bad_outlined,
        ),
    };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          duration: severity == AppSnackSeverity.critical
              ? const Duration(seconds: 6)
              : const Duration(seconds: 3),
          margin: EdgeInsets.all(space.s3),
          content: Container(
            padding: EdgeInsets.symmetric(
              horizontal: space.s3,
              vertical: space.s2_5,
            ),
            decoration: BoxDecoration(
              color: AppPalette.a(bg, 0.96),
              borderRadius: radii.lgBorder,
              border: Border.all(color: AppPalette.a(accent, 0.65)),
              boxShadow: AppShadows.glow(accent, 14, opacity: 0.28),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: accent),
                SizedBox(width: space.s2),
                Expanded(
                  child: Text(
                    resolvedMessage,
                    style: type.mono11.copyWith(color: AppPalette.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }
}
