import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Reusable confirmation & conflict-resolution modal styled with `AppTheme`.
class ObsidianConfirmModal extends StatelessWidget {
  const ObsidianConfirmModal({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.isDanger = false,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final bool isDanger;

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    bool isDanger = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => ObsidianConfirmModal(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        isDanger: isDanger,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;

    return AlertDialog(
      title: Text(
        title,
        style: type.sans14Bold.copyWith(
          color: isDanger ? AppPalette.error : AppPalette.primaryContainer,
        ),
      ),
      content: Text(
        message,
        style: type.mono11.copyWith(color: AppPalette.onSurfaceVariant),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        NeonButton(
          label: confirmLabel,
          variant:
              isDanger ? NeonButtonVariant.danger : NeonButtonVariant.primary,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
