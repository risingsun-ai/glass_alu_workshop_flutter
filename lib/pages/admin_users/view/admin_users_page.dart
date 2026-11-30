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
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_data_table.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';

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
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.navAdminUsers,
                    style: type.sans16.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SegmentedControl<int>(
                    selected: _tab,
                    onChanged: (v) => setState(() => _tab = v),
                    items: const [
                      SegmentedItem(value: 0, label: 'Users'),
                      SegmentedItem(value: 1, label: 'RBAC Matrix'),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_tab == 0) ...[
                ObsidianFilterBar(
                  searchHint: l10n.searchHint,
                  onSearchChanged: (q) => cubit.load(search: q),
                  onRefresh: () => cubit.load(),
                  trailingActions: [
                    NeonButton(
                      label: l10n.actionCreate,
                      icon: Icons.person_add_alt_1,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: () => _showCreateUserDialog(context, cubit),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ObsidianDataTable<Map<String, dynamic>>(
                    items: state.users,
                    isLoading: state.isLoading,
                    emptyMessage: l10n.emptyListMessage,
                    meta: state.meta,
                    onPageChanged: (p) => cubit.load(page: p),
                    columns: const [
                      DataColumn(label: Text('USERNAME')),
                      DataColumn(label: Text('ROLE')),
                      DataColumn(label: Text('STATUS')),
                      DataColumn(label: Text('ACTIONS')),
                    ],
                    rowBuilder: (u) {
                      final id = (u['id'] ?? '').toString();
                      final locked = u['locked_until'] != null;
                      return [
                        DataCell(Text((u['username'] ?? '').toString())),
                        DataCell(Text((u['role'] ?? '').toString())),
                        DataCell(
                          StatusBadge(
                            label: locked ? 'LOCKED' : 'ACTIVE',
                            tone: locked
                                ? StatusTone.occupied
                                : StatusTone.available,
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (locked)
                                NeonButton(
                                  label: 'Unlock',
                                  dense: true,
                                  onPressed: () => cubit.unlockUser(id),
                                )
                              else
                                NeonButton(
                                  label: 'Lock',
                                  variant: NeonButtonVariant.amber,
                                  dense: true,
                                  onPressed: () =>
                                      _showLockDialog(context, cubit, id),
                                ),
                            ],
                          ),
                        ),
                      ];
                    },
                    mobileCardBuilder: (ctx, u) {
                      final id = (u['id'] ?? '').toString();
                      final locked = u['locked_until'] != null;
                      return GlassPanel(
                        type: GlassPanelType.flat,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (u['username'] ?? '').toString(),
                                  style: type.mono12Bold
                                      .copyWith(color: AppPalette.onSurface),
                                ),
                                Text(
                                  (u['role'] ?? '').toString(),
                                  style: type.mono10
                                      .copyWith(color: AppPalette.outline),
                                ),
                              ],
                            ),
                            locked
                                ? NeonButton(
                                    label: 'Unlock',
                                    dense: true,
                                    onPressed: () => cubit.unlockUser(id),
                                  )
                                : NeonButton(
                                    label: 'Lock',
                                    variant: NeonButtonVariant.amber,
                                    dense: true,
                                    onPressed: () =>
                                        _showLockDialog(context, cubit, id),
                                  ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ] else
                Expanded(
                  child: ListView.separated(
                    itemCount: state.rolePermissions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final rp = state.rolePermissions[i];
                      final perms =
                          (rp['permissions'] as List<dynamic>?) ?? const [];
                      return GlassPanel(
                        type: GlassPanelType.flat,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (rp['role'] ?? '').toString(),
                              style: type.mono12Bold
                                  .copyWith(color: AppPalette.primaryContainer),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final p in perms)
                                  ChipBadge(label: p.toString()),
                              ],
                            ),
                          ],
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
    final userCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    var role = WorkshopRole.operator;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create User'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: userCtrl,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<WorkshopRole>(
                initialValue: role,
                items: [
                  for (final r in WorkshopRole.values)
                    DropdownMenuItem(value: r, child: Text(r.value)),
                ],
                onChanged: (v) {
                  if (v != null) role = v;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          NeonButton(
            label: 'Create',
            variant: NeonButtonVariant.primary,
            onPressed: () {
              Navigator.of(ctx).pop();
              cubit.createUser(
                CreateUserRequest(
                  username: userCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  fullName: nameCtrl.text.trim(),
                  password: passCtrl.text,
                  role: role,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showLockDialog(
    BuildContext context,
    AdminUsersCubit cubit,
    String userId,
  ) async {
    final reasonCtrl = TextEditingController(text: 'Shift audit');
    int? duration = 60;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Timed User Lock'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int?>(
              initialValue: duration,
              items: const [
                DropdownMenuItem(value: 15, child: Text('15 min')),
                DropdownMenuItem(value: 60, child: Text('1 hour')),
                DropdownMenuItem(value: 1440, child: Text('24 hours')),
                DropdownMenuItem(value: null, child: Text('Indefinite')),
              ],
              onChanged: (v) => duration = v,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(labelText: 'Reason'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          NeonButton(
            label: 'Lock',
            variant: NeonButtonVariant.amber,
            onPressed: () {
              Navigator.of(ctx).pop();
              cubit.lockUser(userId, duration, reasonCtrl.text.trim());
            },
          ),
        ],
      ),
    );
  }
}
