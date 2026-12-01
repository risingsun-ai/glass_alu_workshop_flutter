import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/painters.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:google_fonts/google_fonts.dart';

/// Screen 1.1: Login & OAuth 2.0 Password Bearer / Authorization Code + PKCE (`/login`).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _userCtrl = TextEditingController(
    text: kDebugMode ? 'supervisor' : '',
  );
  final _passCtrl = TextEditingController(
    text: kDebugMode ? 'Super@2026!' : '',
  );
  final _pkceCodeCtrl = TextEditingController();
  bool _obscurePassword = true;
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    _pkceCodeCtrl.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    final borderRadius = BorderRadius.circular(14);
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        color: AppPalette.outline,
      ),
      floatingLabelStyle: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppPalette.primaryContainer,
      ),
      prefixIcon: Icon(icon, size: 20, color: AppPalette.primaryContainer),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppPalette.chromeInset,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(color: AppPalette.glassStroke),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(
          color: AppPalette.primaryContainer,
          width: 1.6,
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(
          color: AppPalette.a(AppPalette.glassStroke, 0.5),
        ),
      ),
    );
  }

  void _submitPassword(BuildContext context) {
    context.read<AuthBloc>().add(
          AuthPasswordSignInRequested(
            username: _userCtrl.text,
            password: _passCtrl.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
          AppSnack.info(context, state.authorizeUri.toString());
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
            fit: StackFit.expand,
            children: [
              // Technical Blueprint Grid Backdrop
              const CustomPaint(
                painter: BlueprintGridPainter(minorStep: 24, majorStep: 120),
              ),
              // Dual Obsidian Neon Ambient Glows
              Positioned(
                top: -130,
                left: -120,
                child: Container(
                  width: 460,
                  height: 460,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppPalette.a(AppPalette.primaryContainer, 0.15),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -150,
                right: -110,
                child: Container(
                  width: 480,
                  height: 480,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppPalette.a(AppPalette.secondaryViolet, 0.14),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Dynamically Glowing H1 Neon Light Brand Name
                        AnimatedBuilder(
                          animation: _glowController,
                          builder: (context, _) {
                            final t = _glowController.value;
                            final glowColor = Color.lerp(
                              AppPalette.primaryContainer,
                              AppPalette.secondaryViolet,
                              t,
                            )!;
                            final secondaryGlow = Color.lerp(
                              AppPalette.secondaryViolet,
                              AppPalette.statusAvailable,
                              t,
                            )!;
                            return Column(
                              children: [
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: [
                                      AppPalette.primary,
                                      glowColor,
                                      AppPalette.primary,
                                    ],
                                    stops: [0.0, 0.25 + 0.5 * t, 1.0],
                                  ).createShader(bounds),
                                  child: Text(
                                    'Sherrif Glass Shop',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.4,
                                      color: Colors.white,
                                      shadows: [
                                        Shadow(
                                          color: glowColor.withValues(
                                            alpha: 0.55 + 0.35 * t,
                                          ),
                                          blurRadius: 16 + 14 * t,
                                        ),
                                        Shadow(
                                          color: secondaryGlow.withValues(
                                            alpha: 0.45,
                                          ),
                                          blurRadius: 28 + 10 * t,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'ARCHITECTURAL GLASS & ALUMINUM FABRICATION',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 2.2,
                                    color: AppPalette.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 22),

                        // Centered Login Card (enlarged area + larger border radius)
                        Container(
                          decoration: BoxDecoration(
                            color: AppPalette.a(AppPalette.chromePanel, 0.94),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: AppPalette.a(
                                AppPalette.primaryContainer,
                                0.42,
                              ),
                            ),
                            boxShadow: [
                              ...context.shadows.xxl,
                              ...AppShadows.glow(
                                AppPalette.primaryContainer,
                                32,
                                opacity: 0.18,
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Top Multi-Color Neon Light Brand Bar
                              Container(
                                height: 5,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppPalette.primaryContainer,
                                      AppPalette.statusAvailable,
                                      AppPalette.secondaryViolet,
                                      AppPalette.statusWarning,
                                    ],
                                  ),
                                  boxShadow: AppShadows.glow(
                                    AppPalette.primaryContainer,
                                    14,
                                    opacity: 0.65,
                                  ),
                                ),
                              ),
                              // Brand Header Area
                              Container(
                                padding:
                                    const EdgeInsets.fromLTRB(32, 24, 28, 20),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppPalette.a(
                                        AppPalette.primaryContainer,
                                        0.08,
                                      ),
                                      AppPalette.a(
                                        AppPalette.secondaryViolet,
                                        0.05,
                                      ),
                                      Colors.transparent,
                                    ],
                                  ),
                                  border: const Border(
                                    bottom: BorderSide(
                                      color: AppPalette.glassStroke,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: AppPalette.chromeInset,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: AppPalette.primaryContainer,
                                          width: 1.4,
                                        ),
                                        boxShadow: AppShadows.glow(
                                          AppPalette.primaryContainer,
                                          16,
                                          opacity: 0.35,
                                        ),
                                      ),
                                      child: Text(
                                        'SG',
                                        style: GoogleFonts.playfairDisplay(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: AppPalette.primaryContainer,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const StatusDot(
                                                tone: StatusTone.available,
                                                size: 6,
                                                pulse: true,
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  'VITREOUS OS // FAB-SPEC MES',
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppPalette
                                                        .primaryContainer,
                                                    letterSpacing: 1.2,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            l10n.loginTitle,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: AppPalette.onSurface,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            l10n.loginSubtitle,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              color: AppPalette.outline,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: AppPalette.chromeInset,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppPalette.a(
                                            AppPalette.primaryContainer,
                                            0.35,
                                          ),
                                        ),
                                      ),
                                      child: TextButton(
                                        onPressed: () =>
                                            context.read<LocaleCubit>().toggle(),
                                        style: TextButton.styleFrom(
                                          minimumSize: const Size(48, 36),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                        ),
                                        child: Text(
                                          locale.languageCode == 'en'
                                              ? 'EN'
                                              : 'አማ',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppPalette.primaryContainer,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Form Body
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(32, 26, 32, 28),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (state is AuthUnauthenticated &&
                                        state.errorMessage != null) ...[
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        margin:
                                            const EdgeInsets.only(bottom: 16),
                                        decoration: BoxDecoration(
                                          color: AppPalette.a(
                                            AppPalette.statusOccupied,
                                            0.15,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: AppPalette.statusOccupied,
                                          ),
                                        ),
                                        child: Text(
                                          state.errorMessage!,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            color: AppPalette.error,
                                          ),
                                        ),
                                      ),
                                    ],
                                    if (lockedOut) ...[
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        margin:
                                            const EdgeInsets.only(bottom: 16),
                                        decoration: BoxDecoration(
                                          color: AppPalette.errorContainer,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: AppPalette.statusOccupied,
                                          ),
                                        ),
                                        child: Text(
                                          state.message,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            color: AppPalette.onErrorContainer,
                                          ),
                                        ),
                                      ),
                                    ],
                                    TextField(
                                      controller: _userCtrl,
                                      enabled: !submitting,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        color: AppPalette.onSurface,
                                      ),
                                      decoration: _inputDecoration(
                                        label: l10n.usernameLabel,
                                        icon: Icons.person_outline,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    TextField(
                                      controller: _passCtrl,
                                      enabled: !submitting,
                                      obscureText: _obscurePassword,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        color: AppPalette.onSurface,
                                      ),
                                      decoration: _inputDecoration(
                                        label: l10n.passwordLabel,
                                        icon: Icons.lock_outline,
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                            size: 18,
                                            color: AppPalette.outline,
                                          ),
                                          onPressed: () => setState(
                                            () => _obscurePassword =
                                                !_obscurePassword,
                                          ),
                                        ),
                                      ),
                                      onSubmitted: (_) {
                                        if (!submitting && !rateLimited) {
                                          _submitPassword(context);
                                        }
                                      },
                                    ),
                                    const SizedBox(height: 24),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: SizedBox(
                                        height: 48,
                                        child: NeonButton(
                                          label: rateLimited
                                              ? '${l10n.actionSignIn} (${state.retryAfterSeconds}s)'
                                              : (submitting
                                                  ? 'AUTHENTICATING...'
                                                  : l10n.actionSignIn),
                                          icon: submitting
                                              ? Icons.hourglass_top
                                              : Icons.login,
                                          variant: NeonButtonVariant.primary,
                                          expanded: true,
                                          onPressed: submitting || rateLimited
                                              ? null
                                              : () => _submitPassword(context),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: SizedBox(
                                        height: 46,
                                        child: NeonButton(
                                          label: l10n.actionSignInPkce,
                                          icon: Icons.verified_user_outlined,
                                          variant: NeonButtonVariant.ghost,
                                          expanded: true,
                                          onPressed: submitting
                                              ? null
                                              : () => context
                                                  .read<AuthBloc>()
                                                  .add(
                                                    AuthPkceStartRequested(
                                                      username: _userCtrl.text,
                                                      password: _passCtrl.text,
                                                    ),
                                                  ),
                                        ),
                                      ),
                                    ),
                                    if (awaitingPkce) ...[
                                      const SizedBox(height: 16),
                                      SelectableText(
                                        state.authorizeUri.toString(),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          color: AppPalette.primaryContainer,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller: _pkceCodeCtrl,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 13,
                                                color: AppPalette.onSurface,
                                              ),
                                              decoration: _inputDecoration(
                                                label: l10n.pkceCodeLabel,
                                                icon: Icons.vpn_key_outlined,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            child: NeonButton(
                                              label: l10n.actionExchangePkce,
                                              variant:
                                                  NeonButtonVariant.primary,
                                              onPressed: () =>
                                                  context.read<AuthBloc>().add(
                                                        AuthPkceCodeExchanged(
                                                          _pkceCodeCtrl.text,
                                                        ),
                                                      ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                    const SizedBox(height: 20),
                                    Container(
                                      padding: const EdgeInsets.only(top: 14),
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          top: BorderSide(
                                            color: AppPalette.glassStroke,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'OAUTH 2.0 PKCE // S256',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              color: AppPalette.outline,
                                            ),
                                          ),
                                          Text(
                                            'SHERRIF GLASS & ALU MES',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color:
                                                  AppPalette.primaryContainer,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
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
