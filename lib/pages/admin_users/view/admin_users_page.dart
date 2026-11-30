import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/admin_users/cubit/admin_users_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/segmented_control.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';

/// Screen 1.2: Admin User Directory, Timed Lockout & Dynamic RBAC Matrix (`/admin/users`).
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
              // Header
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ADMINISTRATION / IDENTITY & RBAC',
                        style: type.mono10.copyWith(
                          color: AppPalette.primaryContainer,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.navAdminUsers,
                        style: type.sans18.copyWith(
                          color: AppPalette.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SegmentedControl<int>(
                        selected: _tab,
                        onChanged: (v) => setState(() => _tab = v),
                        items: const [
                          SegmentedItem(value: 0, label: 'User Directory'),
                          SegmentedItem(value: 1, label: 'Dynamic RBAC Matrix'),
                        ],
                      ),
                      NeonButton(
                        label: 'Create User',
                        icon: Icons.person_add_alt_1,
                        variant: NeonButtonVariant.primary,
                        dense: true,
                        onPressed: () => _showCreateUserDialog(context, cubit),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // KPI Strip
              ObsidianKpiStrip(
                cards: [
                  MetricCard(
                    label: 'Total Identities',
                    value: '${users.length}',
                    icon: Icons.badge_outlined,
                    tone: StatusTone.cyan,
                  ),
                  MetricCard(
                    label: 'Active Sessions',
                    value: '$activeCount',
                    icon: Icons.verified_user_outlined,
                    tone: StatusTone.available,
                  ),
                  MetricCard(
                    label: 'Locked Accounts',
                    value: '$lockedCount',
                    icon: Icons.lock_clock_outlined,
                    tone: lockedCount > 0 ? StatusTone.occupied : StatusTone.neutral,
                  ),
                  MetricCard(
                    label: 'RBAC Overrides',
                    value: '$overrideCount',
                    icon: Icons.tune_outlined,
                    tone:
                        overrideCount > 0 ? StatusTone.warning : StatusTone.neutral,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Security Policy Banner
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppPalette.a(AppPalette.statusWarning, 0.08),
                  borderRadius: context.radii.lgBorder,
                  border: Border.all(
                    color: AppPalette.a(AppPalette.statusWarning, 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 16,
                      color: AppPalette.statusWarning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Security Policy: Locking or deactivating a user immediately revokes all active OAuth2 refresh tokens & workshop sessions.',
                        style: type.sans11.copyWith(
                          color: AppPalette.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (_tab == 0) ...[
                ObsidianFilterBar(
                  searchHint: 'Search by username, full name or email...',
                  onSearchChanged: (q) => cubit.load(search: q),
                  onRefresh: () => cubit.load(),
                ),
                const SizedBox(height: 8),
                // Role & State Filter Pills
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final role in const [
                        'ALL',
                        'ADMIN',
                        'SUPERVISOR',
                        'SALES',
                        'OPERATOR',
                        'ACCOUNTANT',
                      ]) ...[
                        ChipBadge(
                          label: role == 'ALL' ? 'All Roles' : role,
                          tone: StatusTone.cyan,
                          selected: state.roleFilter == role,
                          onTap: () => cubit.setRoleFilter(role),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Container(
                        width: 1,
                        height: 20,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        color: AppPalette.glassStroke,
                      ),
                      for (final st in const [
                        ('ALL', 'Any State', StatusTone.neutral),
                        ('ACTIVE', 'Active', StatusTone.available),
                        ('LOCKED', 'Locked', StatusTone.occupied),
                        ('INACTIVE', 'Inactive', StatusTone.warning),
                      ]) ...[
                        ChipBadge(
                          label: st.$2,
                          tone: st.$3,
                          selected: state.stateFilter == st.$1,
                          onTap: () => cubit.setStateFilter(st.$1),
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: state.isLoading && state.users.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : state.filteredUsers.isEmpty
                          ? Center(
                              child: Text(
                                'No users match the selected filters.',
                                style: type.sans13.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: state.filteredUsers.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final u = state.filteredUsers[index];
                                return _UserDirectoryCard(
                                  user: u,
                                  onLock: () =>
                                      _showLockDialog(context, cubit, u),
                                  onUnlock: () => cubit
                                      .unlockUser(u['id']?.toString() ?? ''),
                                  onEditRbac: () async {
                                    final detail = await cubit.getUserDetail(
                                      u['id']?.toString() ?? '',
                                    );
                                    if (!context.mounted) return;
                                    _showEditRbacSheet(
                                      context,
                                      cubit,
                                      detail ?? u,
                                      state.rolePermissions,
                                    );
                                  },
                                  onDeactivate: () =>
                                      _confirmDeactivate(context, cubit, u),
                                );
                              },
                            ),
                ),
              ] else
                Expanded(
                  child: _DynamicRbacMatrix(
                    rolePermissions: state.rolePermissions,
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

  Future<void> _showCreateUserDialog(
    BuildContext context,
    AdminUsersCubit cubit,
  ) async {
    final usernameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final fullNameCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    var role = WorkshopRole.operator;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppPalette.chromePanel,
          title: const Text('Create Workshop User'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: usernameCtrl,
                    decoration: const InputDecoration(labelText: 'Username'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: fullNameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: passwordCtrl,
                    obscureText: true,
                    decoration:
                        const InputDecoration(labelText: 'Initial Password'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<WorkshopRole>(
                    value: role,
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: WorkshopRole.values
                        .map(
                          (r) =>
                              DropdownMenuItem(value: r, child: Text(r.value)),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => role = v ?? role),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Create User'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      await cubit.createUser(
        CreateUserRequest(
          username: usernameCtrl.text.trim(),
          email: emailCtrl.text.trim(),
          fullName: fullNameCtrl.text.trim(),
          password: passwordCtrl.text,
          role: role,
        ),
      );
    }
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
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppPalette.chromePanel,
          title: Text('Lock User: ${user['username']}'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Select lockout duration. Active refresh tokens will be revoked immediately.',
                  style: context.type.sans11.copyWith(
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
                TextField(
                  controller: reasonCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Audit Reason'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Lock Account'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      await cubit.lockUser(
        user['id']?.toString() ?? '',
        duration,
        reasonCtrl.text.trim(),
      );
    }
  }

  Future<void> _confirmDeactivate(
    BuildContext context,
    AdminUsersCubit cubit,
    Map<String, dynamic> user,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppPalette.chromePanel,
        title: Text('Deactivate ${user['username']}?'),
        content: const Text(
          'This will permanently mark the account inactive and revoke all active sessions.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await cubit.deactivateUser(user['id']?.toString() ?? '');
    }
  }

  Future<void> _showEditRbacSheet(
    BuildContext context,
    AdminUsersCubit cubit,
    Map<String, dynamic> user,
    List<Map<String, dynamic>> roleMatrix,
  ) async {
    final roleStr = user['role']?.toString() ?? 'OPERATOR';
    var selectedRole = WorkshopRole.values.firstWhere(
      (r) => r.value == roleStr,
      orElse: () => WorkshopRole.operator,
    );
    var isActive = user['is_active'] != false;
    final extra = Set<String>.from(
      ((user['extra_permissions'] as List?) ?? const []).map((e) => '$e'),
    );
    final revoked = Set<String>.from(
      ((user['revoked_permissions'] as List?) ?? const []).map((e) => '$e'),
    );

    final allPerms = <String>{};
    for (final entry in roleMatrix) {
      final perms = (entry['permissions'] as List?) ?? const [];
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
            if (entry['role']?.toString() == selectedRole.value) {
              for (final p in ((entry['permissions'] as List?) ?? const [])) {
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
                        child: DropdownButtonFormField<WorkshopRole>(
                          value: selectedRole,
                          decoration:
                              const InputDecoration(labelText: 'Primary Role'),
                          items: WorkshopRole.values
                              .map(
                                (r) => DropdownMenuItem(
                                  value: r,
                                  child: Text(r.value),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => selectedRole = v);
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
                    'Permission Matrix (Inherited from ${selectedRole.value} vs User Overrides)',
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
                        label: 'Save RBAC Overrides',
                        icon: Icons.save_outlined,
                        variant: NeonButtonVariant.primary,
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await cubit.updateUserRbac(
                            user['id']?.toString() ?? '',
                            UpdateUserRbacRequest(
                              role: selectedRole,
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

class _UserDirectoryCard extends StatelessWidget {
  const _UserDirectoryCard({
    required this.user,
    required this.onLock,
    required this.onUnlock,
    required this.onEditRbac,
    required this.onDeactivate,
  });

  final Map<String, dynamic> user;
  final VoidCallback onLock;
  final VoidCallback onUnlock;
  final VoidCallback onEditRbac;
  final VoidCallback onDeactivate;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fullName = user['full_name']?.toString() ?? 'Unknown';
    final username = user['username']?.toString() ?? '';
    final email = user['email']?.toString() ?? '';
    final role = user['role']?.toString() ?? 'OPERATOR';
    final branch = user['branch_name']?.toString() ??
        user['branch_id']?.toString() ??
        'All Branches';
    final isActive = user['is_active'] != false;
    final lockedUntil = user['locked_until']?.toString();
    final isLocked = lockedUntil != null && lockedUntil.isNotEmpty;
    final extraPerms = (user['extra_permissions'] as List?) ?? const [];
    final revokedPerms = (user['revoked_permissions'] as List?) ?? const [];

    final initials = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

    return GlassPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppPalette.a(AppPalette.primaryContainer, 0.16),
                child: Text(
                  initials.isEmpty ? '?' : initials,
                  style: type.mono12.copyWith(
                    color: AppPalette.primaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            fullName,
                            style: type.sans14.copyWith(
                              color: AppPalette.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(
                          label: role,
                          tone: StatusTone.cyan,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@$username • $email • $branch',
                      style: type.mono10.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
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
            ],
          ),
          if (extraPerms.isNotEmpty || revokedPerms.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final p in extraPerms)
                  StatusBadge(label: '+ $p', tone: StatusTone.available),
                for (final p in revokedPerms)
                  StatusBadge(label: '- $p', tone: StatusTone.occupied),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.end,
            children: [
              NeonButton(
                label: 'Edit RBAC',
                icon: Icons.tune_outlined,
                dense: true,
                onPressed: onEditRbac,
              ),
              if (isLocked)
                NeonButton(
                  label: 'Unlock',
                  icon: Icons.lock_open_outlined,
                  dense: true,
                  onPressed: onUnlock,
                )
              else
                NeonButton(
                  label: 'Lock',
                  icon: Icons.lock_clock_outlined,
                  dense: true,
                  onPressed: onLock,
                ),
              if (isActive)
                NeonButton(
                  label: 'Deactivate',
                  icon: Icons.person_off_outlined,
                  variant: NeonButtonVariant.danger,
                  dense: true,
                  onPressed: onDeactivate,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DynamicRbacMatrix extends StatelessWidget {
  const _DynamicRbacMatrix({
    required this.rolePermissions,
    required this.onTogglePermission,
  });

  final List<Map<String, dynamic>> rolePermissions;
  final void Function(String role, String permission, bool currentlyGranted)
      onTogglePermission;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    if (rolePermissions.isEmpty) {
      return const Center(child: Text('No role permissions loaded.'));
    }

    final roles = rolePermissions
        .map((e) => e['role']?.toString() ?? '')
        .where((r) => r.isNotEmpty)
        .toList();
    final allPerms = <String>{};
    final roleMap = <String, Set<String>>{};
    for (final entry in rolePermissions) {
      final role = entry['role']?.toString() ?? '';
      final perms = ((entry['permissions'] as List?) ?? const [])
          .map((e) => e.toString())
          .toSet();
      roleMap[role] = perms;
      allPerms.addAll(perms);
    }
    final sortedPerms = allPerms.toList()..sort();

    return GlassPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.grid_on_outlined,
                size: 16,
                color: AppPalette.primaryContainer,
              ),
              const SizedBox(width: 8),
              Text(
                'Dynamic Role-Permission Matrix (Tap cells to grant/revoke immediately)',
                style: type.sans12.copyWith(
                  color: AppPalette.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                    AppPalette.chromeHeader,
                  ),
                  dataRowColor: WidgetStateProperty.all(AppPalette.chromeCard),
                  columns: [
                    DataColumn(
                      label: Text(
                        'PERMISSION',
                        style: type.mono10.copyWith(
                          color: AppPalette.primaryContainer,
                        ),
                      ),
                    ),
                    for (final r in roles)
                      DataColumn(
                        label: Text(
                          r,
                          style: type.mono10.copyWith(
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
                              style: type.mono11.copyWith(
                                color: AppPalette.onSurface,
                              ),
                            ),
                          ),
                          for (final r in roles)
                            DataCell(
                              Center(
                                child: Switch(
                                  value: roleMap[r]?.contains(perm) ?? false,
                                  onChanged: (_) => onTogglePermission(
                                    r,
                                    perm,
                                    roleMap[r]?.contains(perm) ?? false,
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
        ],
      ),
    );
  }
}
