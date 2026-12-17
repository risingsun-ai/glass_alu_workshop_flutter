import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/theme/app_blur.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Exact mirror clone of Stitch Screen `618899d281ff4d58a2e25f347c87f481`:
/// "Admin User Directory — Create User Modal".
/// Waits for [onSubmit] network response before closing; displays errors inline.
Future<bool?> showStitchCreateUserModal({
  required BuildContext context,
  required List<BranchDto> branches,
  List<RoleDefinitionDto> roles = const [],
  required Future<String?> Function(CreateUserRequest req) onSubmit,
}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierLabel: AppLocalizations.of(context).modalDismissLabel,
    barrierColor: AppPalette.a(AppPalette.surfaceContainerLowest, 0.80),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (ctx, _, __) => BackdropFilter(
      filter: ctx.blur.modal,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: _StitchCreateUserModal(
            branches: branches,
            roles: roles,
            onSubmit: onSubmit,
          ),
        ),
      ),
    ),
  );
}

class _StitchCreateUserModal extends StatefulWidget {
  const _StitchCreateUserModal({
    required this.branches,
    this.roles = const [],
    required this.onSubmit,
  });
  final List<BranchDto> branches;
  final List<RoleDefinitionDto> roles;
  final Future<String?> Function(CreateUserRequest req) onSubmit;

  @override
  State<_StitchCreateUserModal> createState() => _StitchCreateUserModalState();
}

class _StitchCreateUserModalState extends State<_StitchCreateUserModal> {
  final _fullNameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  WorkshopRole _role = WorkshopRole.supervisor;
  String _roleCode = WorkshopRole.supervisor.value;
  String? _branchId;
  bool _requirePinReset = true;
  bool _issueNfcBadge = true;
  bool _submitting = false;
  String? _errorText;

  static const _tiers = [
    (WorkshopRole.viewer, 'TIER 0', 'VIEWER', 'Read-only Telemetry', false),
    (WorkshopRole.operator, 'TIER 1', 'OPERATOR', 'CNC Table Cycles', false),
    (WorkshopRole.estimator, 'TIER 2', 'ESTIMATOR', 'BOMs & POS Config', false),
    (WorkshopRole.supervisor, 'TIER 3', 'SUPERVISOR', 'Shift Override', false),
    (WorkshopRole.admin, 'TIER 4', 'ADMIN', 'Full Fab Authority', true),
  ];

  void _generatePin() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rng = math.Random.secure();
    final code = List.generate(4, (_) => chars[rng.nextInt(chars.length)]).join();
    setState(() {
      _passwordCtrl.text = 'VX-$code-DELTA';
    });
  }

  void _onFullNameChanged(String val) {
    final parts = val.trim().toLowerCase().split(RegExp(r'\s+'));
    if (parts.length > 1 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      _usernameCtrl.text = '${parts[0][0]}.${parts[1]}';
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      _usernameCtrl.text = parts[0];
    }
    setState(() {});
  }

  String get _inheritancePreview {
    switch (_role) {
      case WorkshopRole.viewer:
        return 'Assigning VIEWER grants read-only shop-floor & report telemetry.';
      case WorkshopRole.operator:
        return 'Assigning OPERATOR inherits Viewer plus CNC table & floor scanner execution.';
      case WorkshopRole.estimator:
        return 'Assigning ESTIMATOR inherits Operator & commercial quote/POS capabilities.';
      case WorkshopRole.supervisor:
        return 'Assigning SUPERVISOR inherits all Operator and Sales/Estimator system capabilities.';
      case WorkshopRole.admin:
        return 'Assigning ADMIN grants full root cluster authority & RBAC policy mutation.';
    }
  }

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
        color: AppPalette.a(AppPalette.surfaceContainerLowest, 0.96),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.glassStroke),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.9),
            blurRadius: 80,
            offset: const Offset(0, 24),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top 2px Glowing Laser Gradient Bar
          Container(
            height: 2,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppPalette.secondaryContainer,
                  AppPalette.primaryContainer,
                  AppPalette.secondaryContainer,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0xB300F0FF),
                  blurRadius: 12,
                ),
              ],
            ),
          ),

          // Modal Header
          Container(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            color: AppPalette.a(AppPalette.surfaceContainerLow, 0.7),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppPalette.a(AppPalette.primaryContainer, 0.15),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: AppPalette.a(AppPalette.primaryContainer, 0.25),
                        blurRadius: 14,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person_add,
                    color: AppPalette.primaryContainer,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Create Workshop Account',
                            style: type.sans18.copyWith(
                              color: AppPalette.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppPalette.primaryContainer,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'ROLE::ADMIN',
                                  style: type.mono10Bold.copyWith(
                                    color: AppPalette.primaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'FAB-SPEC DIRECTORY ID // SECURE CRYPTO INITIALIZATION',
                        style: type.mono10.copyWith(
                          color: AppPalette.onSurfaceVariant,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.a(AppPalette.surfaceContainerHigh, 0.6),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppPalette.surfaceContainer,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            'ESC',
                            style: type.mono10.copyWith(
                              color: AppPalette.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.close,
                          size: 18,
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Form Body
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorText != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: AppPalette.a(AppPalette.statusOccupied, 0.14),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppPalette.a(AppPalette.statusOccupied, 0.45),
                        ),
                      ),
                      child: Text(
                        _errorText!,
                        style: type.sans12.copyWith(
                          color: AppPalette.statusOccupied,
                        ),
                      ),
                    ),
                  ],

                  // SECTION 01: Credentials & Identity
                  _sectionBox(
                    type: type,
                    icon: Icons.fingerprint,
                    title: '01. Credentials & Identity',
                    rightTag: 'SYSTEM ID PROVISIONING',
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final twoCol = box.maxWidth >= 560;
                        final colW = twoCol ? (box.maxWidth - 16) / 2 : box.maxWidth;
                        return Wrap(
                          spacing: 16,
                          runSpacing: 14,
                          children: [
                            SizedBox(
                              width: colW,
                              child: _fieldBlock(
                                type: type,
                                label: AppLocalizations.of(context).adminFullName,
                                icon: Icons.badge_outlined,
                                controller: _fullNameCtrl,
                                hint: 'e.g. Mateo Alvarez',
                                onChanged: _onFullNameChanged,
                              ),
                            ),
                            SizedBox(
                              width: colW,
                              child: _fieldBlock(
                                type: type,
                                label:
                                  AppLocalizations.of(context).adminUsernameHandle,
                                rightLabel: '@${_usernameCtrl.text.isEmpty ? 'handle' : _usernameCtrl.text}',
                                icon: Icons.alternate_email,
                                controller: _usernameCtrl,
                                hint: 'e.g. m.alvarez',
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            SizedBox(
                              width: colW,
                              child: _fieldBlock(
                                type: type,
                                label: AppLocalizations.of(context).adminOrgEmail,
                                icon: Icons.mail_outline,
                                controller: _emailCtrl,
                                hint: 'e.g. mateo.a@vitreous-glass.io',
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
                                        'INITIAL PIN / SECRET TOKEN',
                                        style: type.mono11.copyWith(
                                          color: AppPalette.onSurfaceVariant,
                                        ),
                                      ),
                                      InkWell(
                                        onTap: _generatePin,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.auto_mode,
                                              size: 13,
                                              color: AppPalette.secondaryFixed,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'GENERATE RANDOM',
                                              style: type.mono10Bold.copyWith(
                                                color: AppPalette.secondaryFixed,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller: _passwordCtrl,
                                          style: type.mono12Bold.copyWith(
                                            color: AppPalette.primaryContainer,
                                          ),
                                          decoration: const InputDecoration(
                                            prefixIcon: Icon(
                                              Icons.key,
                                              size: 18,
                                            ),
                                            hintText: 'VX-9402-DELTA',
                                            filled: true,
                                            fillColor: AppPalette
                                                .surfaceContainerLowest,
                                            isDense: true,
                                          ),
                                          onChanged: (_) => setState(() {}),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 9,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppPalette.surfaceContainer,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              _passwordCtrl.text.length >= 8
                                                  ? 'STRONG'
                                                  : 'PIN',
                                              style: type.mono9Bold.copyWith(
                                                color: _passwordCtrl
                                                            .text.length >=
                                                        8
                                                    ? AppPalette.statusAvailable
                                                    : AppPalette.statusWarning,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Row(
                                              children: List.generate(
                                                4,
                                                (i) => Container(
                                                  width: 8,
                                                  height: 3,
                                                  margin: const EdgeInsets.only(
                                                    right: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: _passwordCtrl
                                                                .text.length >=
                                                            (i + 1) * 2
                                                        ? AppPalette
                                                            .statusAvailable
                                                        : AppPalette
                                                            .surfaceContainerHighest,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            2),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),

                  // SECTION 02: Workshop Branch Assignment
                  _sectionBox(
                    type: type,
                    icon: Icons.location_on_outlined,
                    title: '02. Workshop Branch & Bay Assignment',
                    rightTag: 'PHYSICAL LOCATION LOCK',
                    child: DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: _branchId,
                      dropdownColor: AppPalette.surfaceContainer,
                      decoration: const InputDecoration(
                        labelText: 'Assigned Branch Facility',
                        filled: true,
                        fillColor: AppPalette.surfaceContainerLowest,
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text(
                            'All Branches (Global Facility Access)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ...widget.branches.map(
                          (b) => DropdownMenuItem<String?>(
                            value: b.id,
                            child: Text(
                              '${b.code} — ${b.name}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _branchId = v),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // SECTION 03: Initial Role Tier Threshold
                  _sectionBox(
                    type: type,
                    icon: Icons.shield_outlined,
                    iconColor: AppPalette.secondaryFixed,
                    title: '03. Initial Role Tier Threshold',
                    rightTag: 'DYNAMIC RBAC LEVEL',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LayoutBuilder(
                          builder: (context, box) {
                            final cols = box.maxWidth >= 600 ? 5 : 2;
                            final w = (box.maxWidth - (cols - 1) * 8) / cols;
                            return Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _tiers.map((t) {
                                final active = _roleCode == t.$1.value;
                                return SizedBox(
                                  width: w,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(6),
                                    onTap: () => setState(() {
                                      _role = t.$1;
                                      _roleCode = t.$1.value;
                                    }),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 140),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? AppPalette.surfaceContainerHigh
                                            : AppPalette.surfaceContainerLowest,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: active
                                              ? AppPalette.secondaryContainer
                                              : AppPalette.glassStroke,
                                        ),
                                        boxShadow: active
                                            ? [
                                                BoxShadow(
                                                  color: AppPalette.a(
                                                    AppPalette
                                                        .secondaryContainer,
                                                    0.35,
                                                  ),
                                                  blurRadius: 12,
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                t.$2,
                                                style: type.mono9Bold.copyWith(
                                                  color: active
                                                      ? AppPalette.secondaryFixed
                                                      : AppPalette
                                                          .onSurfaceVariant,
                                                ),
                                              ),
                                              if (t.$5)
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 4,
                                                    vertical: 1,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppPalette.a(
                                                      AppPalette
                                                          .secondaryContainer,
                                                      0.3,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            3),
                                                  ),
                                                  child: Text(
                                                    'AUTH',
                                                    style: type.mono8Bold
                                                        .copyWith(
                                                      color: AppPalette
                                                          .secondaryFixed,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            t.$3,
                                            style: type.sans13.copyWith(
                                              color: active
                                                  ? AppPalette.secondaryFixed
                                                  : AppPalette.onSurface,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            t.$4,
                                            style: type.mono9.copyWith(
                                              color:
                                                  AppPalette.onSurfaceVariant,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                        if (widget.roles
                            .any((r) => !_tiers.any((t) => t.$1.value == r.code)))
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: widget.roles
                                      .any((r) => r.code == _roleCode)
                                  ? _roleCode
                                  : null,
                              dropdownColor: AppPalette.surfaceContainer,
                              decoration: const InputDecoration(
                                labelText: 'Or Assign Custom / Dynamic Role Code',
                              ),
                              items: widget.roles
                                  .where((r) => r.isActive)
                                  .map(
                                    (r) => DropdownMenuItem(
                                      value: r.code,
                                      child: Text(
                                        '${r.code} — ${r.displayName}',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v == null) return;
                                setState(() {
                                  _roleCode = v;
                                  _role = WorkshopRole.tryFromString(v) ??
                                      WorkshopRole.viewer;
                                });
                              },
                            ),
                          ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppPalette.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.schema_outlined,
                                size: 17,
                                color: AppPalette.secondaryFixed,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'INHERITANCE PREVIEW: $_inheritancePreview',
                                  style: type.sans12.copyWith(
                                    color: AppPalette.secondaryFixed,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // SECTION 04: Security & Activation Flags
                  _sectionBox(
                    type: type,
                    icon: Icons.verified_outlined,
                    title: '04. Security & Activation Flags',
                    rightTag: 'KIOSK CONSTRAINTS',
                    child: Column(
                      children: [
                        CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          value: _requirePinReset,
                          activeColor: AppPalette.primaryContainer,
                          title: Text(
                            'Require password change on first kiosk barcode scan',
                            style: type.sans12.copyWith(
                              color: AppPalette.onSurface,
                            ),
                          ),
                          onChanged: (v) =>
                              setState(() => _requirePinReset = v ?? true),
                        ),
                        CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          value: _issueNfcBadge,
                          activeColor: AppPalette.primaryContainer,
                          title: Text(
                            'Issue physical NFC / RFID workshop badge access',
                            style: type.sans12.copyWith(
                              color: AppPalette.onSurface,
                            ),
                          ),
                          onChanged: (v) =>
                              setState(() => _issueNfcBadge = v ?? true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sticky Modal Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            color: AppPalette.a(AppPalette.surfaceContainerLow, 0.92),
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
                      Icons.verified_user,
                      size: 16,
                      color: AppPalette.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'SIGNED COMMITTED PROTOCOL // ADMIN',
                      style: type.mono10.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppPalette.surfaceContainerHigh,
                          foregroundColor: AppPalette.onSurface,
                          side: const BorderSide(color: AppPalette.glassStroke),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        onPressed: _submitting
                            ? null
                            : () => Navigator.of(context).pop(false),
                        child: Text(AppLocalizations.of(context).actionCancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      height: 44,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppPalette.primaryContainer,
                          foregroundColor: AppPalette.onPrimary,
                          elevation: 8,
                          shadowColor:
                              AppPalette.a(AppPalette.primaryContainer, 0.55),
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
                                  color: AppPalette.onPrimary,
                                ),
                              )
                            : const Icon(Icons.how_to_reg, size: 18),
                        label: Text(
                          _submitting
                              ? 'Provisioning Account...'
                              : 'Create Account & Push Credentials',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        onPressed: _submitting
                            ? null
                            : () async {
                                if (_usernameCtrl.text.trim().isEmpty ||
                                    _fullNameCtrl.text.trim().isEmpty ||
                                    _emailCtrl.text.trim().isEmpty ||
                                    _passwordCtrl.text.isEmpty) {
                                  setState(
                                    () => _errorText =
                                        'Username, full name, email, and initial PIN/password are required.',
                                  );
                                  return;
                                }
                                setState(() {
                                  _submitting = true;
                                  _errorText = null;
                                });
                                final err = await widget.onSubmit(
                                  CreateUserRequest(
                                    username: _usernameCtrl.text.trim(),
                                    email: _emailCtrl.text.trim(),
                                    fullName: _fullNameCtrl.text.trim(),
                                    password: _passwordCtrl.text,
                                    role: _role,
                                    roleCode: _roleCode,
                                    branchId: _branchId,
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionBox({
    required AppTypography type,
    required IconData icon,
    Color iconColor = AppPalette.primaryContainer,
    required String title,
    required String rightTag,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppPalette.a(AppPalette.surfaceContainerLow, 0.55),
        borderRadius: BorderRadius.circular(8),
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
                  Icon(icon, size: 17, color: iconColor),
                  const SizedBox(width: 8),
                  Text(
                    title.toUpperCase(),
                    style: type.mono11Bold.copyWith(
                      color: iconColor,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
              Text(
                rightTag,
                style: type.mono10.copyWith(
                  color: AppPalette.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _fieldBlock({
    required AppTypography type,
    required String label,
    String? rightLabel,
    required IconData icon,
    required TextEditingController controller,
    required String hint,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: type.mono11.copyWith(color: AppPalette.onSurfaceVariant),
            ),
            if (rightLabel != null)
              Text(
                rightLabel,
                style: type.mono11Bold.copyWith(
                  color: AppPalette.primaryContainer,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          onChanged: onChanged,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 18),
            hintText: hint,
            filled: true,
            fillColor: AppPalette.surfaceContainerLowest,
            isDense: true,
          ),
        ),
      ],
    );
  }
}
