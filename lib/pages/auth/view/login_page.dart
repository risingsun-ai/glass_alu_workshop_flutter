import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

/// Screen 1.1: Login & OAuth 2.0 Password Bearer / Authorization Code + PKCE (`/login`).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _userCtrl = TextEditingController(
    text: kDebugMode ? 'supervisor' : '',
  );
  final _passCtrl = TextEditingController(
    text: kDebugMode ? 'Super@2026!' : '',
  );
  final _pkceCodeCtrl = TextEditingController();

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _pkceCodeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final radii = context.radii;
    final locale = context.watch<LocaleCubit>().state;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated && state.errorMessage != null) {
          AppSnack.error(context, state.errorMessage!);
        } else if (state is AuthRateLimited) {
          AppSnack.warning(context, state.message);
        } else if (state is AuthLockedOut) {
          AppSnack.critical(context, state.message);
        } else if (state is AuthPkceAwaitingCallback) {
          AppSnack.info(
            context,
            state.authorizeUri.toString(),
          );
        }
      },
      builder: (context, state) {
        final submitting = state is AuthSubmitting;
        final rateLimited = state is AuthRateLimited;
        final lockedOut = state is AuthLockedOut;
        final awaitingPkce = state is AuthPkceAwaitingCallback;

        return Scaffold(
          backgroundColor: AppPalette.obsidianBase,
          body: Stack(
            children: [
              // Subtle Obsidian Neon ambient glow
              Positioned(
                top: -120,
                left: -120,
                child: Container(
                  width: 380,
                  height: 380,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppPalette.a(AppPalette.primaryContainer, 0.12),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -140,
                right: -100,
                child: Container(
                  width: 420,
                  height: 420,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppPalette.a(AppPalette.secondaryViolet, 0.10),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: GlassPanel(
                    width: 440,
                    padding: const EdgeInsets.all(28),
                    radius: radii.defaultBorder,
                    shadows: context.shadows.xxl,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppPalette.a(
                                        AppPalette.primaryContainer, 0.14),
                                    borderRadius: radii.defaultBorder,
                                    border: Border.all(
                                        color: AppPalette.primaryContainer),
                                    boxShadow: AppShadows.glow(
                                        AppPalette.primaryContainer, 12,
                                        opacity: 0.25),
                                  ),
                                  child: const Icon(
                                    Icons.layers_outlined,
                                    size: 18,
                                    color: AppPalette.primaryContainer,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'VITREOUS OS // FAB-SPEC',
                                      style: type.mono9Bold.copyWith(
                                        color: AppPalette.primaryContainer,
                                        letterSpacing: 1.1,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.loginTitle,
                                      style: type.sans16.copyWith(
                                        color: AppPalette.onSurface,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      l10n.loginSubtitle,
                                      style: type.mono10
                                          .copyWith(color: AppPalette.outline),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: AppPalette.surfaceContainerLowest,
                                borderRadius: radii.defaultBorder,
                                border:
                                    Border.all(color: AppPalette.glassStroke),
                              ),
                              child: TextButton(
                                onPressed: () =>
                                    context.read<LocaleCubit>().toggle(),
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(44, 34),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                ),
                                child: Text(
                                  locale.languageCode == 'en' ? 'EN' : 'አማ',
                                  style: type.mono11Bold.copyWith(
                                      color: AppPalette.primaryContainer),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                    if (state is AuthUnauthenticated &&
                        state.errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: AppPalette.a(AppPalette.statusOccupied, 0.15),
                          borderRadius: radii.xsBorder,
                          border: Border.all(color: AppPalette.statusOccupied),
                        ),
                        child: Text(
                          state.errorMessage!,
                          style: type.mono10.copyWith(color: AppPalette.error),
                        ),
                      ),
                    ],
                    if (lockedOut) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: AppPalette.errorContainer,
                          borderRadius: radii.xsBorder,
                          border: Border.all(color: AppPalette.statusOccupied),
                        ),
                        child: Text(
                          state.message,
                          style: type.mono10
                              .copyWith(color: AppPalette.onErrorContainer),
                        ),
                      ),
                    ],
                    TextField(
                      controller: _userCtrl,
                      enabled: !submitting,
                      style: type.mono12.copyWith(color: AppPalette.onSurface),
                      decoration: InputDecoration(
                        labelText: l10n.usernameLabel,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passCtrl,
                      enabled: !submitting,
                      obscureText: true,
                      style: type.mono12.copyWith(color: AppPalette.onSurface),
                      decoration: InputDecoration(
                        labelText: l10n.passwordLabel,
                      ),
                      onSubmitted: (_) {
                        if (!submitting && !rateLimited) {
                          context.read<AuthBloc>().add(
                                AuthPasswordSignInRequested(
                                  username: _userCtrl.text,
                                  password: _passCtrl.text,
                                ),
                              );
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    NeonButton(
                      label: rateLimited
                          ? '${l10n.actionSignIn} (${state.retryAfterSeconds}s)'
                          : l10n.actionSignIn,
                      icon: Icons.login,
                      variant: NeonButtonVariant.primary,
                      expanded: true,
                      onPressed: submitting || rateLimited
                          ? null
                          : () => context.read<AuthBloc>().add(
                                AuthPasswordSignInRequested(
                                  username: _userCtrl.text,
                                  password: _passCtrl.text,
                                ),
                              ),
                    ),
                    const SizedBox(height: 10),
                    NeonButton(
                      label: l10n.actionSignInPkce,
                      icon: Icons.verified_user_outlined,
                      variant: NeonButtonVariant.ghost,
                      expanded: true,
                      onPressed: submitting
                          ? null
                          : () => context.read<AuthBloc>().add(
                                AuthPkceStartRequested(
                                  username: _userCtrl.text,
                                  password: _passCtrl.text,
                                ),
                              ),
                    ),
                    if (awaitingPkce) ...[
                      const SizedBox(height: 14),
                      SelectableText(
                        state.authorizeUri.toString(),
                        style: type.mono9
                            .copyWith(color: AppPalette.primaryContainer),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _pkceCodeCtrl,
                              style: type.mono11
                                  .copyWith(color: AppPalette.onSurface),
                              decoration: InputDecoration(
                                labelText: l10n.pkceCodeLabel,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          NeonButton(
                            label: l10n.actionExchangePkce,
                            variant: NeonButtonVariant.primary,
                            onPressed: () => context.read<AuthBloc>().add(
                                  AuthPkceCodeExchanged(_pkceCodeCtrl.text),
                                ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
            ],
          ),
        );
      },
    );
  }
}
