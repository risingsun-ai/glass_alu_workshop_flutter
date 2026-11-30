import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/app_router.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/theme/app_theme.dart' show AppTheme;
import 'package:go_router/go_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final client = await GlassAluApiClient.initialize(
    config: ApiClientConfig.fromEnv({
      'API_BASE_URL': const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://localhost:8080',
      ),
      'OAUTH_CLIENT_ID': 'workshop-web-spa',
      'OAUTH_REDIRECT_URI': 'http://localhost:3000/oauth/callback',
    }),
  );
  runApp(GlassAluWorkshopApp(client: client));
}

class GlassAluWorkshopApp extends StatefulWidget {
  const GlassAluWorkshopApp({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  State<GlassAluWorkshopApp> createState() => _GlassAluWorkshopAppState();
}

class _GlassAluWorkshopAppState extends State<GlassAluWorkshopApp> {
  late final AuthBloc _authBloc;
  late final BranchContextCubit _branchCubit;
  late final LocaleCubit _localeCubit;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(widget.client)..add(const AuthSessionChecked());
    _branchCubit = BranchContextCubit(widget.client);
    _localeCubit = LocaleCubit();
    _router = createAppRouter(
      client: widget.client,
      authBloc: _authBloc,
      initialLocation:
          widget.client.authSession.isAuthenticated ? '/reports/sales' : '/login',
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _authBloc.close();
    _branchCubit.close();
    _localeCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider.value(value: _branchCubit),
        BlocProvider.value(value: _localeCubit),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            _branchCubit.loadBranches(user: state.user);
          }
        },
        child: BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) {
            return MaterialApp.router(
              title: 'Glass & Aluminum Workshop CAD/MES',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.dark(),
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
