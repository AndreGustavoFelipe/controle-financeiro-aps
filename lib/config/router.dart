import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:go_router/go_router.dart';

abstract final class Rotas {
  static const inicio = '/';
}

GoRouter criarRouter() => GoRouter(
  initialLocation: Rotas.inicio,
  routes: [
    GoRoute(
      path: Rotas.inicio,
      builder: (_, _) => const TelaEmBreve('Controle Financeiro'),
    ),
  ],
);
