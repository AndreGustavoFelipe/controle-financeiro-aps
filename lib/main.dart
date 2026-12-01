import 'package:controle_financeiro/config/app_logger.dart';
import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/environment.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLogger.configurar();
  Logger('main').info('ambiente ${ambiente.name}');
  await initializeDateFormatting('pt_BR');
  await setupDependencies();
  final sessao = getIt<SessaoService>();
  await sessao.carregar();
  runApp(App(router: criarRouter(sessao: sessao)));
}

class App extends StatelessWidget {
  const App({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(final BuildContext context) => MaterialApp.router(
    title: 'Controle Financeiro',
    theme: temaClaro(),
    darkTheme: temaEscuro(),
    themeMode: ThemeMode.system,
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    routerConfig: router,
  );
}
