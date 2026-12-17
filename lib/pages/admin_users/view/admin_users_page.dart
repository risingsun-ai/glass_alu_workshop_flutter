import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/admin_users/cubit/admin_users_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/admin_users/widgets/add_permission_scope_modal.dart';
import 'package:glass_alu_workshop_flutter/pages/admin_users/widgets/create_user_modal.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_kpi_grid.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_confirm_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';

/// Screen 1.2: Admin User Directory & Dynamic RBAC Matrix (`/admin/users`).
/// Aligned 1:1 with Stitch `cd03a64af70049608c97264db760fcf2` & `e4b2a83ece494820af8d44dbe518b7a6`.
class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminUsersCubit(client)..load(),
      child: const _AdminUsersView(),
    );
  }
}

class _AdminUsersView extends StatefulWidget {
  const _AdminUsersView();

  @override
  State<_AdminUsersView> createState() => _AdminUsersViewState();
}

class _AdminUsersViewState extends State<_AdminUsersView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<AdminUsersCubit>();
    final isPhone = context.isPhone;

    return BlocConsumer<AdminUsersCubit, AdminUsersState>(
      listener: (context, state) {
        if (state.feedbackMessage != null) {
          AppSnack.show(
            context,
            state.feedbackMessage!,
            state.feedbackSeverity ?? AppSnackSeverity.info,
          );
          cubit.clearFeedback();
        }
      },
      builder: (context, state) {
        final users = state.users;
        final activeCount = users
            .where(
              (u) =>
                  u['is_active'] != false &&
                  (u['locked_until'] == null ||
                      u['locked_until'].toString().isEmpty),
            )
            .length;
        final lockedCount = users
            .where(
              (u) =>
                  u['locked_until'] != null &&
                  u['locked_until'].toString().isNotEmpty,
            )
            .length;
        final overrideCount = users.where((u) {
          final extra = (u['extra_permissions'] as List?) ?? const [];
          final revoked = (u['revoked_permissions'] as List?) ?? const [];
          return extra.isNotEmpty || revoked.isNotEmpty;
        }).length;

        return Padding(
          padding: EdgeInsets.all(isPhone ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianPageHeader(
                breadcrumb:
                    'ADMIN CONSOLE / ACCESS GOVERNANCE / USERS & RBAC MATRIX',
                title: l10n.navAdminUsers,
                rbacPills: const [
                  ObsidianRbacPill(
                    label: 'ROLE::ADMIN',
                    color: AppPalette.secondary,
                  ),
                  ObsidianRbacPill(
                    label: 'SEC_CLAIM_AUTHENTICATED',
                    color: AppPalette.statusAvailable,
                  ),
                ],
                tabs: [
                  ObsidianTabItem(
                    label: l10n.adminUserDirTab,
                    count: users.length,
                    icon: Icons.badge_outlined,
                  ),
                  ObsidianTabItem(
                    label: l10n.adminRbacMatrixTab,
                    count: state.rolePermissions.length,
                    icon: Icons.grid_on_outlined,
                  ),
                ],
                selectedTabIndex: _tab,
                onTabChanged: (v) => setState(() => _tab = v),
                actions: [
                  if (_tab == 1)
                    NeonButton(
                      label: l10n.adminAddPermissionScope,
                      icon: Icons.add_moderator_outlined,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: () =>
                          _openAddScopeModal(context, cubit, state),
                    )
                  else
                    NeonButton(
                      label: l10n.adminCreateWorkshopAccount,
                      icon: Icons.person_add_alt_1,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: () =>
                        _openCreateUserModal(context, cubit, state.roles),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Stitch-exact VitreousKpiGrid (matching ProcurementHubPage)
              VitreousKpiGrid(
                items: [
                  VitreousKpiItem(
                    label: l10n.adminTotalIdentities,
                    value: '${users.length}',
                    icon: Icons.badge_outlined,
                    accentColor: AppPalette.primaryContainer,
                    footerLeft: 'Registered workshop accounts',
                    footerRight: 'OAUTH2 + RBAC',
                  ),
                  VitreousKpiItem(
                    label: l10n.adminActiveSessions,
                    value: '$activeCount',
                    icon: Icons.verified_user_outlined,
                    accentColor: AppPalette.statusAvailable,
                    footerLeft: 'Unlocked & authorized',
                    footerRight: users.isNotEmpty
                        ? '${((activeCount / users.length) * 100).toStringAsFixed(0)}% ACTIVE'
                        : '0% ACTIVE',
                  ),
                  VitreousKpiItem(
                    label: l10n.adminLockedAccounts,
                    value: '$lockedCount',
                    icon: Icons.lock_clock_outlined,
                    accentColor: lockedCount > 0
                        ? AppPalette.statusOccupied
                        : AppPalette.statusAvailable,
                    footerLeft: 'Timed / admin lockouts',
                    footerRight: lockedCount > 0 ? 'REVOKED' : 'CLEAR',
                  ),
                  VitreousKpiItem(
                    label: l10n.adminRbacOverrides,
                    value: '$overrideCount',
                    icon: Icons.tune_outlined,
                    accentColor: overrideCount > 0
                        ? AppPalette.statusWarning
                        : AppPalette.secondary,
                    footerLeft: 'Custom grant/revoke claims',
                    footerRight: '${state.rolePermissions.length} ROLES',
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (_tab == 0)
                Expanded(
                  child: _UserDirectoryTab(
                    state: state,
                    type: type,
                    onSearchChanged: (q) => cubit.load(search: q),
                    onRefresh: () => cubit.load(),
                    onRoleFilter: cubit.setRoleFilter,
                    onStateFilter: cubit.setStateFilter,
                    onLock: (u) => _showLockDialog(context, cubit, u),
                    onUnlock: (u) =>
                        cubit.unlockUser(u['id']?.toString() ?? ''),
                    onEditRbac: (u) async {
                      final detail = await cubit.getUserDetail(
                        u['id']?.toString() ?? '',
                      );
                      if (!context.mounted) return;
                      _showEditRbacSheet(
                        context,
                        cubit,
                        detail ?? u,
                        state.rolePermissions,
                        state.roles,
                      );
                    },
                    onDeactivate: (u) => _confirmDeactivate(context, cubit, u),
                  ),
                )
              else
                Expanded(
                  child: _DynamicRbacMatrix(
                    rolePermissions: state.rolePermissions,
                    roles: state.roles,
                    permissions: state.permissions,
                    onAddScope: () =>
                        _openAddScopeModal(context, cubit, state),
                    onCreatePermission: () =>
                        _openCreatePermissionModal(context, cubit),
                    onCreateRole: () =>
                        _openCreateRoleModal(context, cubit, state),
                    onEditRole: (r) =>
                        _openEditRoleModal(context, cubit, state, r),
                    onDeleteRole: (r) async {
                      final ok = await ObsidianConfirmModal.show(
                        context,
                        title: 'Delete Role ${r.code}?',
                        message:
                            'Remove custom role ${r.displayName} (${r.code}) from RBAC registry?',
                        confirmLabel: 'Delete Role',
                        isDanger: true,
                      );
                      if (ok) await cubit.deleteRole(r.code);
                    },
                    onTogglePermission: (role, permission, currentlyGranted) {
                      cubit.updateRolePermissions(
                        role,
                        UpdateRolePermissionsRequest(
                          add: currentlyGranted ? const [] : [permission],
                          remove: currentlyGranted ? [permission] : const [],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openCreateUserModal(
    BuildContext context,
    AdminUsersCubit cubit,
    List<RoleDefinitionDto> roles,
  ) async {
    final branches = context.read<BranchContextCubit>().state.branches;
    await showStitchCreateUserModal(
      context: context,
      branches: branches,
      roles: roles,
      onSubmit: (req) => cubit.createUser(req),
    );
  }

  Future<void> _openCreatePermissionModal(
    BuildContext context,
    AdminUsersCubit cubit,
  ) async {
    final codeCtrl = TextEditingController();
    final moduleCtrl = TextEditingController(text: 'inventory');
    final descCtrl = TextEditingController();
    String? errorText;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: 'Register Permission Code',
          subtitle: 'Define a granular backend permission scope.',
          icon: Icons.security_outlined,
          endpointTag: 'POST /api/admin/permissions',
          roleTag: 'ADMIN',
          primaryLabel: 'Create Permission',
          onPrimary: () async {
            final code = codeCtrl.text.trim();
            final module = moduleCtrl.text.trim();
            if (code.isEmpty || module.isEmpty) {
              setModalState(
                () => errorText = 'Permission code and module are required.',
              );
              return;
            }
            final err = await cubit.createPermission(
              CreatePermissionRequest(
                code: code,
                module: module,
                description: descCtrl.text.trim().isEmpty
                    ? null
                    : descCtrl.text.trim(),
              ),
            );
            if (!ctx.mounted) return;
            if (err == null) {
              Navigator.pop(ctx);
            } else {
              setModalState(() => errorText = err);
            }
          },
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeCtrl,
                decoration: InputDecoration(
                  labelText: 'Permission Code *',
                  hintText: 'inventory:adjust',
                  errorText: errorText,
                ),
                onChanged: (_) => setModalState(() => errorText = null),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: moduleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Module *',
                  hintText: 'inventory / procurement / sales / admin',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openCreateRoleModal(
    BuildContext context,
    AdminUsersCubit cubit,
    AdminUsersState state,
  ) async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final rankCtrl = TextEditingController(text: '25');
    String? inheritsFrom = state.roles.firstOrNull?.code;
    bool crossBranch = false;
    String? errorText;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: 'Create Dynamic RBAC Role',
          subtitle: 'Add a custom workshop role inheriting from an existing role.',
          icon: Icons.admin_panel_settings_outlined,
          endpointTag: 'POST /api/admin/roles',
          roleTag: 'ADMIN',
          primaryLabel: 'Create Role',
          onPrimary: () async {
            final code = codeCtrl.text.trim().toUpperCase();
            final displayName = nameCtrl.text.trim();
            if (code.isEmpty || displayName.isEmpty) {
              setModalState(
                () => errorText = 'Role code and display name are required.',
              );
              return;
            }
            final err = await cubit.createRole(
              CreateRoleRequest(
                code: code,
                displayName: displayName,
                description: descCtrl.text.trim().isEmpty
                    ? null
                    : descCtrl.text.trim(),
                hierarchyRank: int.tryParse(rankCtrl.text.trim()),
                crossBranchAccess: crossBranch,
                inheritsFrom: inheritsFrom,
              ),
            );
            if (!ctx.mounted) return;
            if (err == null) {
              Navigator.pop(ctx);
            } else {
              setModalState(() => errorText = err);
            }
          },
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: codeCtrl,
                      decoration: InputDecoration(
                        labelText: 'Role Code *',
                        hintText: 'QA_INSPECTOR',
                        errorText: errorText,
                      ),
                      onChanged: (_) => setModalState(() => errorText = null),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: rankCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Hierarchy Rank'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Display Name *',
                  hintText: 'Quality Inspector',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 10),
              if (state.roles.isNotEmpty)
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: inheritsFrom,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration:
                      const InputDecoration(labelText: 'Inherits From Role'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('None (Standalone)'),
                    ),
                    ...state.roles.map(
                      (r) => DropdownMenuItem<String?>(
                        value: r.code,
                        child: Text('${r.code} — ${r.displayName}'),
                      ),
                    ),
                  ],
                  onChanged: (v) => setModalState(() => inheritsFrom = v),
                ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Cross-Branch Access'),
                value: crossBranch,
                onChanged: (v) => setModalState(() => crossBranch = v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openEditRoleModal(
    BuildContext context,
    AdminUsersCubit cubit,
    AdminUsersState state,
    RoleDefinitionDto role,
  ) async {
    final nameCtrl = TextEditingController(text: role.displayName);
    final descCtrl = TextEditingController(text: role.description);
    final rankCtrl = TextEditingController(text: '${role.hierarchyRank}');
    String? inheritsFrom = role.inheritsFrom;
    bool crossBranch = role.crossBranchAccess;
    bool isActive = role.isActive;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: 'Edit Role ${role.code}',
          subtitle: role.isSystem ? 'System role metadata' : 'Custom dynamic role',
          icon: Icons.edit_outlined,
          endpointTag: 'PATCH /api/admin/roles/${role.code}',
          roleTag: 'ADMIN',
          primaryLabel: 'Save Role',
          onPrimary: () async {
            final err = await cubit.updateRole(
              role.code,
              UpdateRoleRequest(
                displayName: nameCtrl.text.trim(),
                description: descCtrl.text.trim(),
                hierarchyRank: int.tryParse(rankCtrl.text.trim()),
                crossBranchAccess: crossBranch,
                inheritsFrom: inheritsFrom,
                isActive: isActive,
              ),
            );
            if (err == null && ctx.mounted) Navigator.pop(ctx);
          },
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Display Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: rankCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Hierarchy Rank'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: state.roles.any((r) => r.code == inheritsFrom)
                    ? inheritsFrom
                    : null,
                dropdownColor: AppPalette.surfaceContainer,
                decoration:
                    const InputDecoration(labelText: 'Inherits From Role'),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('None'),
                  ),
                  ...state.roles
                      .where((r) => r.code != role.code)
                      .map(
                        (r) => DropdownMenuItem<String?>(
                          value: r.code,
                          child: Text('${r.code} — ${r.displayName}'),
                        ),
                      ),
                ],
                onChanged: (v) => setModalState(() => inheritsFrom = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Cross-Branch Access'),
                value: crossBranch,
                onChanged: (v) => setModalState(() => crossBranch = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Active Role'),
                value: isActive,
                onChanged: (v) => setModalState(() => isActive = v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openAddScopeModal(
    BuildContext context,
    AdminUsersCubit cubit,
    AdminUsersState state,
  ) async {
    const tierRoleNames = [
      'VIEWER',
      'OPERATOR',
      'ESTIMATOR',
      'SUPERVISOR',
      'ADMIN',
    ];
    await showStitchAddPermissionScopeModal(
      context: context,
      onSubmit: (res) {
        final targetRole = tierRoleNames[res.minTierIndex.clamp(0, 4)];
        return cubit.updateRolePermissions(
          targetRole,
          UpdateRolePermissionsRequest(add: [res.scopeKey]),
        );
      },
    );
  }

  Future<void> _showLockDialog(
    BuildContext context,
    AdminUsersCubit cubit,
    Map<String, dynamic> user,
  ) async {
    final reasonCtrl = TextEditingController(
      text: 'Administrative lockout by supervisor',
    );
    int? duration = 60;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => ObsidianModal(
          title: AppLocalizations.of(ctx).adminLockAccountTitle,
          subtitle: AppLocalizations.of(ctx)
              .adminLockAccountSubtitle(user['username']?.toString() ?? ''),
          icon: Icons.lock_clock_outlined,
          endpointTag: 'POST /api/admin/users/:id/lock',
          roleTag: 'ADMIN',
          primaryColor: AppPalette.statusOccupied,
          primaryLabel: AppLocalizations.of(ctx).adminLockAccountAction,
          primaryIcon: Icons.lock_outline,
          width: 480,
          onPrimary: () async {
            Navigator.of(ctx).pop();
            await cubit.lockUser(
              user['id']?.toString() ?? '',
              duration,
              reasonCtrl.text.trim(),
            );
          },
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Select lockout duration. Active refresh tokens will be revoked immediately.',
                style: ctx.type.sans12.copyWith(
                  color: AppPalette.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final opt in const [
                    (15, '15 min'),
                    (60, '1 hour'),
                    (1440, '24 hours'),
                    (null, 'Indefinite'),
                  ])
                    ChipBadge(
                      label: opt.$2,
                      tone: StatusTone.occupied,
                      selected: duration == opt.$1,
                      onTap: () => setState(() => duration = opt.$1),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: reasonCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Audit Reason'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDeactivate(
    BuildContext context,
    AdminUsersCubit cubit,
    Map<String, dynamic> user,
  ) async {
    final ok = await ObsidianConfirmModal.show(
      context,
      title: 'Deactivate ${user['username']}?',
      message:
          'This will permanently mark the account inactive and revoke all active sessions.',
      confirmLabel: 'Deactivate',
      isDanger: true,
    );
    if (ok) {
      await cubit.deactivateUser(user['id']?.toString() ?? '');
    }
  }

  Future<void> _showEditRbacSheet(
    BuildContext context,
    AdminUsersCubit cubit,
    Map<String, dynamic> user,
    List<Map<String, dynamic>> roleMatrix,
    List<RoleDefinitionDto> roles,
  ) async {
    final roleStr =
        (user['role_code'] ?? user['role'])?.toString().toUpperCase() ??
            'OPERATOR';
    final roleOptions = <String>{
      ...roles.map((r) => r.code.toUpperCase()),
      ...WorkshopRole.values.map((r) => r.value),
      roleStr,
    }.toList();
    var selectedRoleCode = roleStr;
    var isActive = user['is_active'] != false;
    final extra = Set<String>.from(
      ((user['extra_permissions'] as List?) ?? const []).map((e) => '$e'),
    );
    final revoked = Set<String>.from(
      ((user['revoked_permissions'] as List?) ?? const []).map((e) => '$e'),
    );

    final allPerms = <String>{};
    for (final entry in roleMatrix) {
      final perms = ((entry['effective_permissions'] as List?) ??
          (entry['direct_permissions'] as List?) ??
          (entry['permissions'] as List?) ??
          const []);
      for (final p in perms) {
        allPerms.add(p.toString());
      }
    }
    allPerms.addAll(extra);
    allPerms.addAll(revoked);
    final sortedPerms = allPerms.toList()..sort();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppPalette.chromePanel,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final inherited = <String>{};
          for (final entry in roleMatrix) {
            final entryRole =
                (entry['role_code'] ?? entry['role'])?.toString().toUpperCase();
            if (entryRole == selectedRoleCode) {
              final perms = ((entry['effective_permissions'] as List?) ??
                  (entry['direct_permissions'] as List?) ??
                  (entry['permissions'] as List?) ??
                  const []);
              for (final p in perms) {
                inherited.add(p.toString());
              }
            }
          }

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.78,
            maxChildSize: 0.94,
            builder: (ctx, scrollCtrl) => Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Edit User RBAC & Overrides',
                              style: context.type.sans16.copyWith(
                                color: AppPalette.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${user['full_name'] ?? ''} (@${user['username'] ?? ''})',
                              style: context.type.mono11.copyWith(
                                color: AppPalette.primaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: selectedRoleCode,
                          dropdownColor: AppPalette.surfaceContainer,
                          decoration:
                              const InputDecoration(labelText: 'Primary Role'),
                          items: roleOptions
                              .map(
                                (r) => DropdownMenuItem(
                                  value: r,
                                  child: Text(
                                    r,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => selectedRoleCode = v);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Active',
                            style: context.type.sans12.copyWith(
                              color: AppPalette.onSurface,
                            ),
                          ),
                          Switch(
                            value: isActive,
                            onChanged: (v) => setState(() => isActive = v),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Permission Matrix (Inherited from $selectedRoleCode vs User Overrides)',
                    style: context.type.sans11.copyWith(
                      color: AppPalette.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollCtrl,
                      itemCount: sortedPerms.length,
                      separatorBuilder: (_, __) => const Divider(
                        height: 1,
                        color: AppPalette.glassStroke,
                      ),
                      itemBuilder: (_, i) {
                        final perm = sortedPerms[i];
                        final isInherited = inherited.contains(perm);
                        final isExtra = extra.contains(perm);
                        final isRevoked = revoked.contains(perm);
                        final effective =
                            (isInherited && !isRevoked) || isExtra;

                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            perm,
                            style: context.type.mono11.copyWith(
                              color: AppPalette.onSurface,
                            ),
                          ),
                          subtitle: Text(
                            isExtra
                                ? '+ EXTRA OVERRIDE'
                                : isRevoked
                                    ? '- REVOKED OVERRIDE'
                                    : isInherited
                                        ? 'INHERITED FROM ROLE'
                                        : 'NOT GRANTED',
                            style: context.type.mono9.copyWith(
                              color: isExtra
                                  ? AppPalette.statusAvailable
                                  : isRevoked
                                      ? AppPalette.statusOccupied
                                      : AppPalette.onSurfaceVariant,
                            ),
                          ),
                          trailing: Switch(
                            value: effective,
                            onChanged: (grant) {
                              setState(() {
                                if (grant) {
                                  revoked.remove(perm);
                                  if (!isInherited) {
                                    extra.add(perm);
                                  }
                                } else {
                                  extra.remove(perm);
                                  if (isInherited) {
                                    revoked.add(perm);
                                  }
                                }
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 8),
                      NeonButton(
                        label: AppLocalizations.of(ctx).adminSaveRbacOverrides,
                        icon: Icons.save_outlined,
                        variant: NeonButtonVariant.primary,
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await cubit.updateUserRbac(
                            user['id']?.toString() ?? '',
                            UpdateUserRbacRequest(
                              role: WorkshopRole.tryFromString(selectedRoleCode) ??
                                  WorkshopRole.viewer,
                              roleCode: selectedRoleCode,
                              extraPermissions: extra.toList(),
                              revokedPermissions: revoked.toList(),
                              isActive: isActive,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Tab 0: Stitch `cd03a64af70049608c97264db760fcf2` User Directory Data Grid.
class _UserDirectoryTab extends StatelessWidget {
  const _UserDirectoryTab({
    required this.state,
    required this.type,
    required this.onSearchChanged,
    required this.onRefresh,
    required this.onRoleFilter,
    required this.onStateFilter,
    required this.onLock,
    required this.onUnlock,
    required this.onEditRbac,
    required this.onDeactivate,
  });

  final AdminUsersState state;
  final AppTypography type;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onRefresh;
  final ValueChanged<String> onRoleFilter;
  final ValueChanged<String> onStateFilter;
  final ValueChanged<Map<String, dynamic>> onLock;
  final ValueChanged<Map<String, dynamic>> onUnlock;
  final ValueChanged<Map<String, dynamic>> onEditRbac;
  final ValueChanged<Map<String, dynamic>> onDeactivate;

  Color _roleAccent(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN':
        return AppPalette.secondary;
      case 'SUPERVISOR':
        return AppPalette.primaryContainer;
      case 'OPERATOR':
        return AppPalette.statusWarning;
      case 'SALES':
        return AppPalette.statusAvailable;
      default:
        return AppPalette.onSurfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final users = state.filteredUsers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Stitch Unified Filter Controller (`bg-surface-container-low/90 rounded-xl p-4`)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppPalette.a(AppPalette.surfaceContainerLow, 0.92),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppPalette.glassStroke),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: onSearchChanged,
                      style: type.sans13.copyWith(color: AppPalette.onSurface),
                      decoration: const InputDecoration(
                        hintText:
                            'Filter by name, @username, email, or branch...',
                        prefixIcon: Icon(Icons.person_search, size: 18),
                        filled: true,
                        fillColor: AppPalette.surfaceContainerLowest,
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    tooltip: AppLocalizations.of(context).adminRefreshDirectory,
                    onPressed: onRefresh,
                    icon: const Icon(
                      Icons.refresh,
                      color: AppPalette.primaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'ROLE:',
                    style: type.mono10Bold.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                  for (final role in const [
                    'ALL',
                    'ADMIN',
                    'SUPERVISOR',
                    'ESTIMATOR',
                    'OPERATOR',
                    'VIEWER',
                  ])
                    ChipBadge(
                      label: role,
                      tone: StatusTone.cyan,
                      selected: state.roleFilter == role,
                      onTap: () => onRoleFilter(role),
                    ),
                  const SizedBox(width: 8),
                  Text(
                    'STATE:',
                    style: type.mono10Bold.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                  for (final st in const [
                    ('ALL', 'ALL', StatusTone.neutral),
                    ('ACTIVE', 'ACTIVE', StatusTone.available),
                    ('LOCKED', 'LOCKED', StatusTone.occupied),
                    ('INACTIVE', 'INACTIVE', StatusTone.warning),
                  ])
                    ChipBadge(
                      label: st.$2,
                      tone: st.$3,
                      selected: state.stateFilter == st.$1,
                      onTap: () => onStateFilter(st.$1),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Stitch User Directory Data Grid (`bg-surface-container-lowest rounded-xl`)
        Expanded(
          child: state.isLoading && state.users.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : users.isEmpty
                  ? Center(
                      child: Text(
                        'No users match the selected filters.',
                        style: type.sans13.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppPalette.glassStroke),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: LayoutBuilder(
                        builder: (context, box) {
                          if (box.maxWidth < 820) {
                            return ListView.separated(
                              padding: const EdgeInsets.all(12),
                              itemCount: users.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, i) =>
                                  _buildCompactCard(context, users[i]),
                            );
                          }
                          return SingleChildScrollView(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: box.maxWidth,
                                ),
                                child: DataTable(
                                  headingRowColor: WidgetStateProperty.all(
                                    AppPalette.surfaceContainerLow,
                                  ),
                                  dataRowMinHeight: 68,
                                  dataRowMaxHeight: 82,
                                  horizontalMargin: 18,
                                  columnSpacing: 22,
                                  columns: [
                                    DataColumn(
                                      label: Text(
                                        'USER / IDENTITY',
                                        style: type.mono10Bold.copyWith(
                                          color: AppPalette.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'PRIMARY ROLE',
                                        style: type.mono10Bold.copyWith(
                                          color: AppPalette.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'GRANULAR OVERRIDES',
                                        style: type.mono10Bold.copyWith(
                                          color: AppPalette.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'SESSION & SECURITY STATE',
                                        style: type.mono10Bold.copyWith(
                                          color: AppPalette.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      numeric: true,
                                      label: Text(
                                        'QUICK ACTIONS',
                                        style: type.mono10Bold.copyWith(
                                          color: AppPalette.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                  rows: users
                                      .map((u) => _buildDataRow(context, u))
                                      .toList(),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  DataRow _buildDataRow(BuildContext context, Map<String, dynamic> u) {
    final fullName = u['full_name']?.toString() ?? 'Unknown';
    final username = u['username']?.toString() ?? '';
    final email = u['email']?.toString() ?? '';
    final role = u['role']?.toString() ?? 'OPERATOR';
    final branchName = u['branch_name']?.toString() ?? '';
    final branchCode = u['branch_code']?.toString() ?? '';
    final branchId = u['branch_id']?.toString() ?? '';
    final branch = branchName.isNotEmpty
        ? (branchCode.isNotEmpty ? '$branchCode — $branchName' : branchName)
        : (branchId.isNotEmpty ? branchId : 'All Branches');
    final isActive = u['is_active'] != false;
    final lockedUntil = u['locked_until']?.toString();
    final isLocked = lockedUntil != null && lockedUntil.isNotEmpty;
    final extraPerms = (u['extra_permissions'] as List?) ?? const [];
    final revokedPerms = (u['revoked_permissions'] as List?) ?? const [];
    final accent = _roleAccent(role);
    final initials = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

    return DataRow(
      cells: [
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppPalette.a(accent, 0.22),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppPalette.a(accent, 0.25),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Text(
                      initials.isEmpty ? '?' : initials,
                      style: type.mono12Bold.copyWith(color: accent),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: isLocked
                            ? AppPalette.statusOccupied
                            : isActive
                                ? AppPalette.statusAvailable
                                : AppPalette.statusWarning,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppPalette.surfaceContainerLowest,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        fullName,
                        style: type.sans14.copyWith(
                          color: AppPalette.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '@$username',
                        style: type.mono11Bold.copyWith(
                          color: AppPalette.primary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '$email • $branch',
                    style: type.mono10.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppPalette.a(accent, 0.15),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: AppPalette.a(accent, 0.2),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Text(
              role,
              style: type.mono10Bold.copyWith(color: accent),
            ),
          ),
        ),
        DataCell(
          extraPerms.isEmpty && revokedPerms.isEmpty
              ? Text(
                  'Inherited Only',
                  style: type.mono10.copyWith(color: AppPalette.outline),
                )
              : Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final p in extraPerms.take(2))
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppPalette.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '+$p',
                          style: type.mono9Bold.copyWith(
                            color: AppPalette.statusAvailable,
                          ),
                        ),
                      ),
                    for (final p in revokedPerms.take(2))
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppPalette.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '-$p',
                          style: type.mono9Bold.copyWith(
                            color: AppPalette.statusOccupied,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        DataCell(
          StatusBadge(
            label: isLocked
                ? 'LOCKED'
                : isActive
                    ? 'ACTIVE'
                    : 'INACTIVE',
            tone: isLocked
                ? StatusTone.occupied
                : isActive
                    ? StatusTone.available
                    : StatusTone.warning,
            pulse: isLocked,
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NeonButton(
                label: 'Edit RBAC',
                icon: Icons.tune,
                dense: true,
                onPressed: () => onEditRbac(u),
              ),
              const SizedBox(width: 6),
              if (isLocked)
                NeonButton(
                  label: 'Unlock',
                  icon: Icons.lock_open,
                  variant: NeonButtonVariant.green,
                  dense: true,
                  onPressed: () => onUnlock(u),
                )
              else
                NeonButton(
                  label: 'Timed Lock',
                  icon: Icons.lock_clock,
                  variant: NeonButtonVariant.amber,
                  dense: true,
                  onPressed: () => onLock(u),
                ),
              if (isActive) ...[
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Deactivate Account',
                  icon: const Icon(
                    Icons.person_off_outlined,
                    size: 18,
                    color: AppPalette.statusOccupied,
                  ),
                  onPressed: () => onDeactivate(u),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompactCard(BuildContext context, Map<String, dynamic> u) {
    final fullName = u['full_name']?.toString() ?? 'Unknown';
    final username = u['username']?.toString() ?? '';
    final role = u['role']?.toString() ?? 'OPERATOR';
    final isActive = u['is_active'] != false;
    final isLocked = u['locked_until'] != null &&
        u['locked_until'].toString().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainer,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$fullName (@$username)',
                  style: type.sans14.copyWith(
                    color: AppPalette.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              StatusBadge(label: role, tone: StatusTone.cyan),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              NeonButton(
                label: 'Edit RBAC',
                icon: Icons.tune,
                dense: true,
                onPressed: () => onEditRbac(u),
              ),
              if (isLocked)
                NeonButton(
                  label: 'Unlock',
                  icon: Icons.lock_open,
                  variant: NeonButtonVariant.green,
                  dense: true,
                  onPressed: () => onUnlock(u),
                )
              else
                NeonButton(
                  label: 'Lock',
                  icon: Icons.lock_clock,
                  variant: NeonButtonVariant.amber,
                  dense: true,
                  onPressed: () => onLock(u),
                ),
              if (isActive)
                NeonButton(
                  label: 'Deactivate',
                  icon: Icons.person_off_outlined,
                  variant: NeonButtonVariant.danger,
                  dense: true,
                  onPressed: () => onDeactivate(u),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tab 1: Stitch `e4b2a83ece494820af8d44dbe518b7a6` Dynamic RBAC & Permission Matrix.
class _DynamicRbacMatrix extends StatefulWidget {
  const _DynamicRbacMatrix({
    required this.rolePermissions,
    required this.roles,
    required this.permissions,
    required this.onAddScope,
    required this.onCreatePermission,
    required this.onCreateRole,
    required this.onEditRole,
    required this.onDeleteRole,
    required this.onTogglePermission,
  });

  final List<Map<String, dynamic>> rolePermissions;
  final List<RoleDefinitionDto> roles;
  final List<PermissionDefinitionDto> permissions;
  final VoidCallback onAddScope;
  final VoidCallback onCreatePermission;
  final VoidCallback onCreateRole;
  final void Function(RoleDefinitionDto role) onEditRole;
  final void Function(RoleDefinitionDto role) onDeleteRole;
  final void Function(String role, String permission, bool currentlyGranted)
      onTogglePermission;

  @override
  State<_DynamicRbacMatrix> createState() => _DynamicRbacMatrixState();
}

class _DynamicRbacMatrixState extends State<_DynamicRbacMatrix> {
  String _search = '';
  String _domainFilter = 'ALL';

  String _domainOf(String perm) {
    final p = perm.toLowerCase();
    if (p.contains('cut') || p.contains('job') || p.contains('floor')) {
      return 'CUTTING';
    }
    if (p.contains('stock') || p.contains('inventory') || p.contains('material')) {
      return 'INVENTORY';
    }
    if (p.contains('procure') || p.contains('invoice') || p.contains('supplier')) {
      return 'PROCUREMENT';
    }
    if (p.contains('sales') || p.contains('quote') || p.contains('customer')) {
      return 'SALES';
    }
    return 'ADMIN';
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    if (widget.rolePermissions.isEmpty) {
      return const Center(child: Text('No role permissions loaded.'));
    }

    final roles = widget.rolePermissions
        .map((e) => (e['role_code'] ?? e['role'])?.toString() ?? '')
        .where((r) => r.isNotEmpty)
        .toList();
    final allPerms = <String>{
      ...widget.permissions.map((p) => p.code),
    };
    final roleEffectiveMap = <String, Set<String>>{};
    final roleDirectMap = <String, Set<String>>{};

    for (final entry in widget.rolePermissions) {
      final role = (entry['role_code'] ?? entry['role'])?.toString() ?? '';
      final effective = ((entry['effective_permissions'] as List?) ??
              (entry['permissions'] as List?) ??
              const [])
          .map((e) => e.toString())
          .toSet();
      final direct = ((entry['direct_permissions'] as List?) ?? const [])
          .map((e) => e.toString())
          .toSet();
      roleEffectiveMap[role] = {...effective, ...direct};
      roleDirectMap[role] = direct;
      allPerms.addAll(effective);
      allPerms.addAll(direct);
    }

    final q = _search.trim().toLowerCase();
    final sortedPerms = (allPerms.toList()..sort()).where((p) {
      if (_domainFilter != 'ALL' && _domainOf(p) != _domainFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      return p.toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Stitch Role Inheritance Chain Visualizer Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppPalette.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppPalette.glassStroke),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (int i = 0; i < roles.length; i++) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${roles[i]} (T$i)',
                        style: type.mono10Bold.copyWith(
                          color: i == roles.length - 1
                              ? AppPalette.secondaryFixed
                              : AppPalette.primaryContainer,
                        ),
                      ),
                    ),
                    if (i < roles.length - 1)
                      const Icon(
                        Icons.arrow_forward,
                        size: 14,
                        color: AppPalette.onSurfaceVariant,
                      ),
                  ],
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const StatusBadge(
                    label: 'Explicit',
                    tone: StatusTone.available,
                  ),
                  const SizedBox(width: 6),
                  const StatusBadge(
                    label: 'Inherited',
                    tone: StatusTone.cyan,
                  ),
                  const SizedBox(width: 10),
                  NeonButton(
                    label: 'New Role',
                    icon: Icons.badge_outlined,
                    dense: true,
                    variant: NeonButtonVariant.ghost,
                    onPressed: widget.onCreateRole,
                  ),
                  const SizedBox(width: 6),
                  NeonButton(
                    label: 'New Perm',
                    icon: Icons.key_outlined,
                    dense: true,
                    variant: NeonButtonVariant.ghost,
                    onPressed: widget.onCreatePermission,
                  ),
                  const SizedBox(width: 6),
                  NeonButton(
                    label: 'Add Scope',
                    icon: Icons.add,
                    dense: true,
                    variant: NeonButtonVariant.ghost,
                    onPressed: widget.onAddScope,
                  ),
                ],
              ),
              if (widget.roles.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: widget.roles.map((r) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppPalette.surfaceContainer,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppPalette.glassStroke),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${r.code} (${r.displayName})',
                              style: type.mono10Bold.copyWith(
                                color: r.isActive
                                    ? AppPalette.onSurface
                                    : AppPalette.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              onTap: () => widget.onEditRole(r),
                              child: const Icon(
                                Icons.edit_outlined,
                                size: 13,
                                color: AppPalette.primaryContainer,
                              ),
                            ),
                            if (!r.isSystem) ...[
                              const SizedBox(width: 4),
                              InkWell(
                                onTap: () => widget.onDeleteRole(r),
                                child: const Icon(
                                  Icons.delete_outline,
                                  size: 13,
                                  color: AppPalette.statusOccupied,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Matrix Search & Domain Filter Bar
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppPalette.a(AppPalette.surfaceContainerLowest, 0.94),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppPalette.glassStroke),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  color: AppPalette.a(AppPalette.surfaceContainerLow, 0.5),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 280,
                        child: TextField(
                          onChanged: (v) => setState(() => _search = v),
                          style: type.sans12.copyWith(
                            color: AppPalette.onSurface,
                          ),
                          decoration: InputDecoration(
                            hintText: AppLocalizations.of(context).adminFilterScopesHint,
                            prefixIcon: const Icon(Icons.search, size: 17),
                            filled: true,
                            fillColor: AppPalette.surfaceContainer,
                            isDense: true,
                          ),
                        ),
                      ),
                      for (final dom in const [
                        'ALL',
                        'CUTTING',
                        'INVENTORY',
                        'PROCUREMENT',
                        'SALES',
                        'ADMIN',
                      ])
                        ChipBadge(
                          label: dom,
                          tone: StatusTone.cyan,
                          selected: _domainFilter == dom,
                          onTap: () => setState(() => _domainFilter = dom),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: sortedPerms.isEmpty
                      ? Center(
                          child: Text(
                            'No permission scopes match the filter.',
                            style: type.sans13.copyWith(
                              color: AppPalette.onSurfaceVariant,
                            ),
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, box) => SingleChildScrollView(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: box.maxWidth,
                                ),
                                child: DataTable(
                                  headingRowColor: WidgetStateProperty.all(
                                    AppPalette.surfaceContainerLow,
                                  ),
                                  dataRowColor: WidgetStateProperty.all(
                                    AppPalette.surfaceContainerLowest,
                                  ),
                                  columns: [
                                    DataColumn(
                                      label: Text(
                                        'PERMISSION SCOPE',
                                        style: type.mono10Bold.copyWith(
                                          color: AppPalette.primaryContainer,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'DOMAIN',
                                        style: type.mono10Bold.copyWith(
                                          color: AppPalette.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    for (final r in roles)
                                      DataColumn(
                                        label: Text(
                                          r,
                                          style: type.mono10Bold.copyWith(
                                            color: AppPalette.onSurface,
                                          ),
                                        ),
                                      ),
                                  ],
                                  rows: [
                                    for (final perm in sortedPerms)
                                      DataRow(
                                        cells: [
                                          DataCell(
                                            Text(
                                              perm,
                                              style: type.mono11Bold.copyWith(
                                                color: AppPalette.primary,
                                              ),
                                            ),
                                          ),
                                          DataCell(
                                            StatusBadge(
                                              label: _domainOf(perm),
                                              tone: StatusTone.cyan,
                                            ),
                                          ),
                                          for (final r in roles)
                                            DataCell(
                                              Center(
                                                child: Switch(
                                                  value: roleEffectiveMap[r]
                                                          ?.contains(perm) ??
                                                      false,
                                                  onChanged: (_) =>
                                                      widget.onTogglePermission(
                                                    r,
                                                    perm,
                                                    roleDirectMap[r]
                                                            ?.contains(perm) ??
                                                        roleEffectiveMap[r]
                                                            ?.contains(perm) ??
                                                        false,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
