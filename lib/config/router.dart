import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/abas/abas_view.dart';
import 'package:controle_financeiro/ui/features/analise/analise_view.dart';
import 'package:controle_financeiro/ui/features/categorias/categorias_view.dart';
import 'package:controle_financeiro/ui/features/categorias/nova_categoria_view.dart';
import 'package:controle_financeiro/ui/features/conta/cadastro_view.dart';
import 'package:controle_financeiro/ui/features/conta/entrar_view.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamento_view.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamentos_view.dart';
import 'package:controle_financeiro/ui/features/mais/mais_view.dart';
import 'package:controle_financeiro/ui/features/metas/meta_view.dart';
import 'package:controle_financeiro/ui/features/metas/metas_view.dart';
import 'package:controle_financeiro/ui/features/metas/nova_meta_view.dart';
import 'package:controle_financeiro/ui/features/orcamento/limites_view.dart';
import 'package:controle_financeiro/ui/features/orcamento/orcamento_view.dart';
import 'package:controle_financeiro/ui/features/painel/painel_view.dart';
import 'package:controle_financeiro/ui/features/recorrencias/nova_recorrencia_view.dart';
import 'package:controle_financeiro/ui/features/recorrencias/pendencias_view.dart';
import 'package:controle_financeiro/ui/features/recorrencias/recorrencias_view.dart';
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
  static String limites(final DateTime competencia) =>
      '$orcamento/limites?mes=${competencia.year.toString().padLeft(4, '0')}-'
      '${competencia.month.toString().padLeft(2, '0')}';
  static const metas = '/metas';
  static const novaMeta = '/metas/nova';
  static String meta(final int id, {final bool aportar = false}) =>
      '$metas/$id${aportar ? '?aportar=1' : ''}';
  static const mais = '/mais';
  static const categorias = '/categorias';
  static String novaCategoria(final TipoLancamento tipo) =>
      '$categorias/nova?tipo=${tipo.name}';
  static const recorrencias = '/recorrencias';
  static const novaRecorrencia = '/recorrencias/nova';
  static const pendencias = '/recorrencias/pendencias';
  static const analise = '/analise';
  static const inicial = painel;
}

GoRouter criarRouter({required final SessaoService sessao}) {
  final raiz = GlobalKey<NavigatorState>();

  // Empilhada sobre as abas: o formulário e o detalhe cobrem a barra de navegação.
  GoRoute empilhada(
    final String caminho,
    final Widget Function(GoRouterState estado) tela, {
    final List<RouteBase> rotas = const [],
  }) => GoRoute(
    path: caminho,
    parentNavigatorKey: raiz,
    builder: (_, final estado) => tela(estado),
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
          aba(Rotas.painel, () => const PainelView()),
          aba(
            Rotas.lancamentos,
            () => const LancamentosView(),
            rotas: [
              empilhada('novo', (_) => const LancamentoView()),
              // O id que não é número não existe: a tela mostra "não encontrado".
              empilhada(
                ':id',
                (final estado) => LancamentoView(
                  id: int.tryParse(estado.pathParameters['id'] ?? '') ?? 0,
                ),
              ),
            ],
          ),
          aba(
            Rotas.orcamento,
            () => const OrcamentoView(),
            rotas: [
              empilhada(
                'limites',
                (final estado) => LimitesView(
                  competencia: DateTime.tryParse(
                    '${estado.uri.queryParameters['mes']}-01',
                  ),
                ),
              ),
            ],
          ),
          aba(
            Rotas.metas,
            () => const MetasView(),
            rotas: [
              empilhada('nova', (_) => const NovaMetaView()),
              empilhada(
                ':id',
                (final estado) => MetaView(
                  id: int.tryParse(estado.pathParameters['id'] ?? '') ?? 0,
                  aportar: estado.uri.queryParameters['aportar'] == '1',
                ),
              ),
            ],
          ),
          aba(Rotas.mais, () => const MaisView()),
        ],
      ),
      empilhada(
        Rotas.categorias,
        (_) => const CategoriasView(),
        rotas: [
          empilhada(
            'nova',
            (final estado) => NovaCategoriaView(
              tipo: TipoLancamento.values
                  .asNameMap()[estado.uri.queryParameters['tipo']],
            ),
          ),
        ],
      ),
      empilhada(
        Rotas.recorrencias,
        (_) => const RecorrenciasView(),
        rotas: [
          empilhada('nova', (_) => const NovaRecorrenciaView()),
          empilhada('pendencias', (_) => const PendenciasView()),
        ],
      ),
      empilhada(Rotas.analise, (_) => const AnaliseView()),
    ],
  );
}
