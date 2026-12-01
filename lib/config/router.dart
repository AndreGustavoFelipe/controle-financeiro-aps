import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/abas/abas_view.dart';
import 'package:controle_financeiro/ui/features/conta/cadastro_view.dart';
import 'package:controle_financeiro/ui/features/conta/entrar_view.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamento_view.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamentos_view.dart';
import 'package:controle_financeiro/ui/features/mais/mais_view.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

abstract final class Rotas {
  static const entrar = '/entrar';
  static const cadastro = '/cadastro';
  static const painel = '/painel';
  static const lancamentos = '/lancamentos';
  static const novoLancamento = '/lancamentos/novo';
  static String lancamento(final int id) => '$lancamentos/$id';
  static const orcamento = '/orcamento';
  static const metas = '/metas';
  static const mais = '/mais';
  static const categorias = '/categorias';
  static const recorrencias = '/recorrencias';
  static const pendencias = '/recorrencias/pendencias';
  static const analise = '/analise';
  static const inicial = lancamentos;
}

GoRouter criarRouter({required final SessaoService sessao}) {
  final raiz = GlobalKey<NavigatorState>();

  // Empilhada sobre as abas: o formulário e o detalhe cobrem a barra de navegação.
  GoRoute empilhada(
    final String caminho,
    final Widget Function() tela, {
    final List<RouteBase> rotas = const [],
  }) => GoRoute(
    path: caminho,
    parentNavigatorKey: raiz,
    builder: (_, _) => tela(),
    routes: rotas,
  );

  StatefulShellBranch aba(
    final String caminho,
    final Widget Function() tela, {
    final List<RouteBase> rotas = const [],
  }) => StatefulShellBranch(
    routes: [GoRoute(path: caminho, builder: (_, _) => tela(), routes: rotas)],
  );

  return GoRouter(
    navigatorKey: raiz,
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
      StatefulShellRoute.indexedStack(
        builder: (_, _, final navegacao) => AbasView(navegacao: navegacao),
        branches: [
          aba(Rotas.painel, () => const TelaEmBreve('Painel')),
          aba(
            Rotas.lancamentos,
            () => const LancamentosView(),
            rotas: [
              empilhada('novo', () => const LancamentoView()),
              empilhada(':id', () => const TelaEmBreve('Lançamento')),
            ],
          ),
          aba(
            Rotas.orcamento,
            () => const TelaEmBreve('Orçamento'),
            rotas: [
              empilhada('limites', () => const TelaEmBreve('Limites do mês')),
            ],
          ),
          aba(
            Rotas.metas,
            () => const TelaEmBreve('Metas'),
            rotas: [
              empilhada('nova', () => const TelaEmBreve('Nova meta')),
              empilhada(':id', () => const TelaEmBreve('Meta')),
            ],
          ),
          aba(Rotas.mais, () => const MaisView()),
        ],
      ),
      empilhada(
        Rotas.categorias,
        () => const TelaEmBreve('Categorias'),
        rotas: [empilhada('nova', () => const TelaEmBreve('Nova categoria'))],
      ),
      empilhada(
        Rotas.recorrencias,
        () => const TelaEmBreve('Recorrências'),
        rotas: [
          empilhada('nova', () => const TelaEmBreve('Nova recorrência')),
          empilhada('pendencias', () => const TelaEmBreve('Pendências')),
        ],
      ),
      empilhada(Rotas.analise, () => const TelaEmBreve('Análise de gastos')),
    ],
  );
}
