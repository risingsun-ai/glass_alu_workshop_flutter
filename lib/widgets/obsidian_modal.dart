import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/theme/app_blur.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_spacing.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Displays an Obsidian Neon modal matching Stitch screen `618899d281ff4d58a2e25f347c87f481`
/// with 28px backdrop blur and crisp dark glass framing.
Future<T?> showObsidianModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: AppLocalizations.of(context).modalDismissLabel,
    barrierColor: AppPalette.a(AppPalette.obsidianBase, 0.72),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (ctx, _, __) => BackdropFilter(
      filter: ctx.blur.modal,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: builder(ctx),
        ),
      ),
    ),
  );
}

/// Stitch-aligned modal frame (`Admin User Directory — Create User Modal` style).
class ObsidianModal extends StatelessWidget {
  const ObsidianModal({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    this.endpointTag,
    this.roleTag,
    this.protocolLabel,
    this.primaryIcon = Icons.check,
    this.primaryColor = AppPalette.primaryContainer,
    this.cancelLabel,
    this.width = 640,
    this.isSubmitting = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget body;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? endpointTag;
  final String? roleTag;
  final String? protocolLabel;
  final IconData primaryIcon;
  final Color primaryColor;
  final String? cancelLabel;
  final double width;
  final bool isSubmitting;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final radii = context.radii;
    final space = context.space;
    final effectiveProtocol = protocolLabel ?? l10n.modalProtocolLabel;
    final effectiveCancel = cancelLabel ?? l10n.actionCancel;
    final maxH = MediaQuery.of(context).size.height * 0.88;
    final maxW =
        (MediaQuery.of(context).size.width - space.s8).clamp(300.0, width);

    return Container(
      width: maxW,
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLowest,
        borderRadius: radii.lgBorder,
        border: Border.all(color: AppPalette.a(AppPalette.outline, 0.28)),
        boxShadow: [
          ...context.shadows.xxl,
          BoxShadow(
            color: AppPalette.a(primaryColor, 0.12),
            blurRadius: 28,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header ──────────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
            decoration: const BoxDecoration(
              color: AppPalette.surfaceContainerLowest,
              border: Border(bottom: BorderSide(color: AppPalette.glassStroke)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppPalette.a(primaryColor, 0.14),
                    borderRadius: radii.defaultBorder,
                    border: Border.all(color: primaryColor),
                    boxShadow: AppShadows.glow(primaryColor, 12, opacity: 0.25),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 18, color: primaryColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            title,
                            style: type.sans16.copyWith(
                              color: AppPalette.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (endpointTag != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppPalette.a(primaryColor, 0.12),
                                borderRadius: radii.smBorder,
                                border: Border.all(
                                  color: AppPalette.a(primaryColor, 0.35),
                                ),
                              ),
                              child: Text(
                                '• $endpointTag',
                                style: type.mono9Bold.copyWith(
                                  color: primaryColor,
                                ),
                              ),
                            ),
                          if (roleTag != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppPalette.a(
                                  AppPalette.secondaryViolet,
                                  0.15,
                                ),
                                borderRadius: radii.smBorder,
                              ),
                              child: Text(
                                '• $roleTag',
                                style: type.mono9Bold.copyWith(
                                  color: AppPalette.secondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle.toUpperCase(),
                        style: type.mono9.copyWith(
                          color: AppPalette.outline,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: radii.defaultBorder,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.surfaceContainer,
                      borderRadius: radii.defaultBorder,
                      border: Border.all(color: AppPalette.glassStroke),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'ESC',
                          style: type.mono9Bold.copyWith(
                            color: AppPalette.outline,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.close,
                          size: 14,
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Scrollable Body ─────────────────────────────────────────────────
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: body,
            ),
          ),

          // ── Footer ──────────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              color: AppPalette.surfaceContainerLowest,
              border: Border(top: BorderSide(color: AppPalette.glassStroke)),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 14,
                      color: AppPalette.outline,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      effectiveProtocol,
                      style: type.mono9.copyWith(color: AppPalette.outline),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton(
                      onPressed: isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(84, 40),
                        foregroundColor: AppPalette.onSurfaceVariant,
                        side: const BorderSide(color: AppPalette.glassStroke),
                        backgroundColor: AppPalette.surfaceContainer,
                      ),
                      child: Text(effectiveCancel, style: type.sans12Semi),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: radii.defaultBorder,
                        boxShadow: onPrimary != null
                            ? AppShadows.glow(primaryColor, 14, opacity: 0.35)
                            : const [],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: isSubmitting ? null : onPrimary,
                        icon: isSubmitting
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppPalette.onPrimary,
                                ),
                              )
                            : Icon(primaryIcon, size: 16),
                        label: Text(
                          primaryLabel,
                          style: type.sans12Bold.copyWith(
                            color: AppPalette.onPrimaryFixed,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(140, 40),
                          backgroundColor: primaryColor,
                          foregroundColor: AppPalette.onPrimaryFixed,
                          side: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Numbered section card inside [ObsidianModal] (`01. CREDENTIALS & IDENTITY`).
class ObsidianModalSection extends StatelessWidget {
  const ObsidianModalSection({
    super.key,
    required this.number,
    required this.title,
    required this.child,
    this.tag,
    this.icon,
    this.accentColor = AppPalette.primaryContainer,
  });

  final String number;
  final String title;
  final Widget child;
  final String? tag;
  final IconData? icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLowest,
        borderRadius: radii.defaultBorder,
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 14, color: accentColor),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    '$number. ${title.toUpperCase()}',
                    style: type.mono10Bold.copyWith(
                      color: accentColor,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              if (tag != null)
                Text(
                  tag!.toUpperCase(),
                  style: type.mono8.copyWith(color: AppPalette.outline),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Material(
            type: MaterialType.transparency,
            child: child,
          ),
        ],
      ),
    );
  }
}
