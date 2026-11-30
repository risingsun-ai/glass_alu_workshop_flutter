import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/theme/app_theme.dart' show AppTheme;
import 'pages/job_optimization/view/optimization_page.dart' show OptimizationPage;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GlassAluApiClient.initialize(
    config: ApiClientConfig.fromEnv({
      'API_BASE_URL': 'http://localhost:8080',
      'OAUTH_CLIENT_ID': 'workshop-web-spa',
    }),
  );
  runApp(const GlassAluWorkshopApp());
}

class GlassAluWorkshopApp extends StatelessWidget {
  const GlassAluWorkshopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Glass & Aluminum Workshop CAD/MES',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const OptimizationPage(),
    );
  }
}
