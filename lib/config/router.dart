import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/ui/features/conta/cadastro_view.dart';
import 'package:controle_financeiro/ui/features/conta/entrar_view.dart';
import 'package:controle_financeiro/ui/features/mais/mais_view.dart';
import 'package:go_router/go_router.dart';

abstract final class Rotas {
  static const entrar = '/entrar';
  static const cadastro = '/cadastro';
  static const mais = '/mais';
  static const inicial = mais;
}

GoRouter criarRouter({required final SessaoService sessao}) => GoRouter(
  initialLocation: Rotas.inicial,
  refreshListenable: sessao,
  redirect: (_, final estado) {
    final semSessaoPermitida =
        estado.matchedLocation == Rotas.entrar ||
        estado.matchedLocation == Rotas.cadastro;
    if (!sessao.autenticado) return semSessaoPermitida ? null : Rotas.entrar;
    return semSessaoPermitida ? Rotas.inicial : null;
  },
  routes: [
    GoRoute(path: Rotas.entrar, builder: (_, _) => const EntrarView()),
    GoRoute(path: Rotas.cadastro, builder: (_, _) => const CadastroView()),
    GoRoute(path: Rotas.mais, builder: (_, _) => const MaisView()),
  ],
);
