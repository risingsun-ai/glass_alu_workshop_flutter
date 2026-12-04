import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/theme/app_blur.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

class AddPermissionScopeResult {
  const AddPermissionScopeResult({
    required this.scopeKey,
    required this.title,
    required this.domain,
    required this.minTierIndex,
    required this.rationale,
    required this.safetyCritical,
  });

  final String scopeKey;
  final String title;
  final String domain;
  final int minTierIndex;
  final String rationale;
  final bool safetyCritical;
}

/// Exact mirror clone of Stitch Screen `3cb867dde4d9490a9a20e7374bae703c`:
/// "Admin RBAC Matrix — Add Permission Scope Modal".
/// Waits for [onSubmit] network response before closing; displays errors inline.
Future<bool?> showStitchAddPermissionScopeModal({
  required BuildContext context,
  String? initialScopeKey,
  required Future<String?> Function(AddPermissionScopeResult res) onSubmit,
}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierLabel: AppLocalizations.of(context).modalDismissLabel,
    barrierColor: AppPalette.a(AppPalette.surfaceContainerLowest, 0.85),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (ctx, _, __) => BackdropFilter(
      filter: ctx.blur.modal,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: _StitchAddPermissionScopeModal(
            initialScopeKey: initialScopeKey,
            onSubmit: onSubmit,
          ),
        ),
      ),
    ),
  );
}

class _StitchAddPermissionScopeModal extends StatefulWidget {
  const _StitchAddPermissionScopeModal({
    this.initialScopeKey,
    required this.onSubmit,
  });
  final String? initialScopeKey;
  final Future<String?> Function(AddPermissionScopeResult res) onSubmit;

  @override
  State<_StitchAddPermissionScopeModal> createState() =>
      _StitchAddPermissionScopeModalState();
}

class _StitchAddPermissionScopeModalState
    extends State<_StitchAddPermissionScopeModal> {
  late final TextEditingController _scopeCtrl = TextEditingController(
    text: widget.initialScopeKey ?? 'cutting:kerf_auto_compensate',
  );
  final _titleCtrl = TextEditingController(
    text: 'Automatic Kerf Compensation Override',
  );
  final _rationaleCtrl = TextEditingController(
    text:
        'Allows automated and manual live adjustment of CNC diamond waterjet kerf offsets (±0.50mm) during active nesting execution runs.',
  );

  int _domainIdx = 0;
  int _minTierIdx = 3; // SUPERVISOR default
  bool _safetyCritical = true;
  bool _submitting = false;
  String? _errorText;

  static const _domains = [
    ('CNC', 'Domain 1: CNC', 'Cutting & Table Ops', Icons.precision_manufacturing),
    ('STOCK', 'Domain 2: Stock', 'Inventory & Offcuts', Icons.inventory_2_outlined),
    ('POS', 'Domain 3: POS', 'Estimator & Orders', Icons.point_of_sale),
    ('RBAC', 'Domain 4: RBAC', 'IAM & Audit Logs', Icons.security),
  ];

  static const _tiers = [
    ('TIER 0', 'VIEWER'),
    ('TIER 1', 'OPERATOR'),
    ('TIER 2', 'ESTIMATOR'),
    ('TIER 3', 'SUPERVISOR'),
    ('TIER 4', 'ADMIN'),
  ];

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final size = MediaQuery.of(context).size;
    final maxW = (size.width - 32).clamp(320.0, 896.0);
    final maxH = size.height * 0.90;

    return Container(
      width: maxW,
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: BoxDecoration(
        color: AppPalette.a(AppPalette.surfaceContainerLow, 0.96),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppPalette.a(AppPalette.primaryContainer, 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: AppPalette.a(AppPalette.primaryContainer, 0.18),
            blurRadius: 50,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.8),
            blurRadius: 50,
            offset: const Offset(0, 24),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top 2px Neon Glow Accent Bar
          Container(
            height: 2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppPalette.primaryContainer,
                  Colors.transparent,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppPalette.primaryContainer,
                  blurRadius: 8,
                ),
              ],
            ),
          ),

          // Modal Header
          Container(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            color: AppPalette.a(AppPalette.surfaceContainerLow, 0.85),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppPalette.a(
                                AppPalette.primaryContainer,
                                0.12,
                              ),
                              borderRadius: BorderRadius.circular(6),
                              boxShadow: [
                                BoxShadow(
                                  color: AppPalette.a(
                                    AppPalette.primaryContainer,
                                    0.25,
                                  ),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.shield_outlined,
                              size: 20,
                              color: AppPalette.primaryContainer,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Add Permission Scope',
                              style: type.sans18.copyWith(
                                fontSize: 22,
                                color: AppPalette.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'SCHEMA MUTATION // DYNAMIC RBAC',
                            style: type.mono10.copyWith(
                              color: AppPalette.onSurfaceVariant,
                              letterSpacing: 0.8,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.a(
                                AppPalette.statusAvailable,
                                0.12,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'SPEC: v4.8-STABLE',
                              style: type.mono9Bold.copyWith(
                                color: AppPalette.statusAvailable,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppPalette.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 18,
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Body
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorText != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppPalette.a(AppPalette.statusOccupied, 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _errorText!,
                        style: type.sans12.copyWith(
                          color: AppPalette.statusOccupied,
                        ),
                      ),
                    ),
                  ],

                  // ROW 1: Slug Identifier & Scope Title
                  LayoutBuilder(
                    builder: (context, box) {
                      final twoCol = box.maxWidth >= 560;
                      final colW = twoCol ? (box.maxWidth - 20) / 2 : box.maxWidth;
                      return Wrap(
                        spacing: 20,
                        runSpacing: 14,
                        children: [
                          SizedBox(
                            width: colW,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'PERMISSION SCOPE KEY *',
                                      style: type.mono11Bold.copyWith(
                                        color: AppPalette.onSurface,
                                      ),
                                    ),
                                    Text(
                                      'colon-delimited',
                                      style: type.mono10.copyWith(
                                        color: AppPalette.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _scopeCtrl,
                                  style: type.mono12Bold.copyWith(
                                    color: AppPalette.primary,
                                  ),
                                  decoration: const InputDecoration(
                                    prefixText: '# ',
                                    suffixIcon: Icon(
                                      Icons.verified,
                                      size: 18,
                                      color: AppPalette.statusAvailable,
                                    ),
                                    filled: true,
                                    fillColor: AppPalette.surfaceContainerHigh,
                                    isDense: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: colW,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'SCOPE TITLE / DISPLAY LABEL *',
                                      style: type.mono11Bold.copyWith(
                                        color: AppPalette.onSurface,
                                      ),
                                    ),
                                    Text(
                                      'UI Presentation',
                                      style: type.mono10.copyWith(
                                        color: AppPalette.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _titleCtrl,
                                  decoration: const InputDecoration(
                                    suffixIcon: Icon(
                                      Icons.badge_outlined,
                                      size: 18,
                                      color: AppPalette.primaryContainer,
                                    ),
                                    filled: true,
                                    fillColor: AppPalette.surfaceContainerHigh,
                                    isDense: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 18),

                  // ROW 2: Target Domain Classification (4 cards)
                  Text(
                    'TARGET DOMAIN CLASSIFICATION *',
                    style: type.mono11Bold.copyWith(color: AppPalette.onSurface),
                  ),
                  const SizedBox(height: 8),
                  LayoutBuilder(
                    builder: (context, box) {
                      final cols = box.maxWidth >= 560 ? 4 : 2;
                      final w = (box.maxWidth - (cols - 1) * 10) / cols;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: List.generate(_domains.length, (i) {
                          final d = _domains[i];
                          final selected = _domainIdx == i;
                          return SizedBox(
                            width: w,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(6),
                              onTap: () => setState(() => _domainIdx = i),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppPalette.surfaceContainerHigh
                                      : AppPalette.surfaceContainer,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: selected
                                        ? AppPalette.a(
                                            AppPalette.primaryContainer,
                                            0.6,
                                          )
                                        : AppPalette.glassStroke,
                                  ),
                                  boxShadow: selected
                                      ? [
                                          BoxShadow(
                                            color: AppPalette.a(
                                              AppPalette.primaryContainer,
                                              0.2,
                                            ),
                                            blurRadius: 10,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Icon(
                                          d.$4,
                                          size: 18,
                                          color: selected
                                              ? AppPalette.primaryContainer
                                              : AppPalette.onSurfaceVariant,
                                        ),
                                        if (selected)
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              color: AppPalette.primaryContainer,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      d.$2,
                                      style: type.sans13.copyWith(
                                        color: selected
                                            ? AppPalette.primary
                                            : AppPalette.onSurface,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      d.$3,
                                      style: type.mono10.copyWith(
                                        color: AppPalette.onSurfaceVariant,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                  const SizedBox(height: 18),

                  // ROW 3: Governance & Security Rationale
                  Text(
                    'GOVERNANCE & SECURITY RATIONALE',
                    style: type.mono11Bold.copyWith(color: AppPalette.onSurface),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _rationaleCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: AppPalette.surfaceContainerHigh,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // ROW 4: Monotonic Role Tier Selector (5 pills)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'MINIMUM ROLE TIER THRESHOLD (INHERITANCE BASE)',
                        style: type.mono11Bold.copyWith(
                          color: AppPalette.onSurface,
                        ),
                      ),
                      Text(
                        'MONOTONIC CASCADE ACTIVE',
                        style: type.mono10Bold.copyWith(
                          color: AppPalette.primaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, box) {
                      final cols = box.maxWidth >= 560 ? 5 : 2;
                      final w = (box.maxWidth - (cols - 1) * 8) / cols;
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(_tiers.length, (i) {
                          final t = _tiers[i];
                          final isSelected = i == _minTierIdx;
                          final isInherited = i > _minTierIdx;
                          final isBlocked = i < _minTierIdx;

                          return SizedBox(
                            width: w,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(6),
                              onTap: () => setState(() => _minTierIdx = i),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppPalette.surfaceContainerHigh
                                      : isInherited
                                          ? AppPalette.a(
                                              AppPalette.secondaryContainer,
                                              0.15,
                                            )
                                          : AppPalette.a(
                                              AppPalette.surfaceContainerLowest,
                                              0.65,
                                            ),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppPalette.primaryContainer
                                        : isInherited
                                            ? AppPalette.a(
                                                AppPalette.secondaryContainer,
                                                0.45,
                                              )
                                            : AppPalette.glassStroke,
                                    width: isSelected ? 1.5 : 1.0,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: AppPalette.a(
                                              AppPalette.primaryContainer,
                                              0.35,
                                            ),
                                            blurRadius: 14,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      t.$1,
                                      style: type.mono10Bold.copyWith(
                                        color: isSelected
                                            ? AppPalette.primaryContainer
                                            : isInherited
                                                ? AppPalette.secondaryFixed
                                                : AppPalette.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      t.$2,
                                      style: type.sans13.copyWith(
                                        color: isSelected
                                            ? AppPalette.primary
                                            : isInherited
                                                ? AppPalette.secondary
                                                : AppPalette.onSurface,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          isBlocked
                                              ? Icons.lock
                                              : isSelected
                                                  ? Icons.check_circle
                                                  : Icons.all_inclusive,
                                          size: 12,
                                          color: isBlocked
                                              ? AppPalette.statusOccupied
                                              : isSelected
                                                  ? AppPalette.statusAvailable
                                                  : AppPalette.secondaryFixed,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          isBlocked
                                              ? 'BLOCKED'
                                              : isSelected
                                                  ? 'GRANTED'
                                                  : 'INHERIT',
                                          style: type.mono9Bold.copyWith(
                                            color: isBlocked
                                                ? AppPalette.statusOccupied
                                                : isSelected
                                                    ? AppPalette.statusAvailable
                                                    : AppPalette.secondaryFixed,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // ROW 5: Safety-Critical Operation Flag
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppPalette.a(AppPalette.surfaceContainerHigh, 0.5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppPalette.a(AppPalette.statusWarning, 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppPalette.a(AppPalette.statusWarning, 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.warning_amber_rounded,
                            color: AppPalette.statusWarning,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Safety-Critical Operation Flag',
                                    style: type.sans14.copyWith(
                                      color: AppPalette.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppPalette.a(
                                        AppPalette.statusWarning,
                                        0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'OSHA ENFORCED',
                                      style: type.mono9Bold.copyWith(
                                        color: AppPalette.statusWarning,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                'Requires dual-supervisor sign-off on shop floor tablet kiosks prior to execution.',
                                style: type.sans12.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _safetyCritical,
                          activeThumbColor: AppPalette.statusWarning,
                          onChanged: (v) => setState(() => _safetyCritical = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Modal Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            color: AppPalette.surfaceContainerLow,
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppPalette.surfaceContainer,
                      foregroundColor: AppPalette.onSurfaceVariant,
                      side: const BorderSide(color: AppPalette.glassStroke),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(false),
                    child: Text(AppLocalizations.of(context).adminCancelEscKey),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppPalette.primaryContainer,
                      foregroundColor: AppPalette.onPrimaryContainer,
                      elevation: 8,
                      shadowColor:
                          AppPalette.a(AppPalette.primaryContainer, 0.45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    icon: _submitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppPalette.onPrimaryContainer,
                            ),
                          )
                        : const Icon(Icons.bolt, size: 18),
                    label: Text(
                      _submitting
                          ? 'Committing Scope...'
                          : 'Register & Commit Permission Scope',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    onPressed: _submitting
                        ? null
                        : () async {
                            final key = _scopeCtrl.text.trim();
                            if (key.isEmpty) {
                              setState(
                                () => _errorText =
                                    'Permission scope key is required.',
                              );
                              return;
                            }
                            setState(() {
                              _submitting = true;
                              _errorText = null;
                            });
                            final err = await widget.onSubmit(
                              AddPermissionScopeResult(
                                scopeKey: key,
                                title: _titleCtrl.text.trim(),
                                domain: _domains[_domainIdx].$1,
                                minTierIndex: _minTierIdx,
                                rationale: _rationaleCtrl.text.trim(),
                                safetyCritical: _safetyCritical,
                              ),
                            );
                            if (!context.mounted) return;
                            if (err == null) {
                              Navigator.of(context).pop(true);
                            } else {
                              setState(() {
                                _submitting = false;
                                _errorText = err;
                              });
                            }
                          },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
