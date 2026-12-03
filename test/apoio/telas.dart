import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/categoria_service.dart';
import 'package:controle_financeiro/data/services/meta_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/analise/analise_view_model.dart';
import 'package:controle_financeiro/ui/features/categorias/categorias_view_model.dart';
import 'package:controle_financeiro/ui/features/categorias/nova_categoria_view_model.dart';
import 'package:controle_financeiro/ui/features/conta/cadastro_view_model.dart';
import 'package:controle_financeiro/ui/features/conta/entrar_view_model.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamento_view_model.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamentos_view_model.dart';
import 'package:controle_financeiro/ui/features/mais/mais_view_model.dart';
import 'package:controle_financeiro/ui/features/metas/meta_view_model.dart';
import 'package:controle_financeiro/ui/features/metas/metas_view_model.dart';
import 'package:controle_financeiro/ui/features/metas/nova_meta_view_model.dart';
import 'package:controle_financeiro/ui/features/orcamento/limites_view_model.dart';
import 'package:controle_financeiro/ui/features/orcamento/orcamento_view_model.dart';
import 'package:controle_financeiro/ui/features/painel/painel_view_model.dart';
import 'package:controle_financeiro/ui/features/recorrencias/nova_recorrencia_view_model.dart';
import 'package:controle_financeiro/ui/features/recorrencias/pendencias_view_model.dart';
import 'package:controle_financeiro/ui/features/recorrencias/recorrencias_view_model.dart';

import 'conta.dart';
import 'lancamentos.dart';

void registrarTelas(final AppDatabase db, final Conta conta) {
  final orcamento = criarOrcamento(db, conta.sessao);
  final lancamentos = criarLancamentos(db, conta.sessao, orcamento: orcamento);
  final categorias = CategoriaService(
    dao: db.categoriaDao,
    sessao: conta.sessao,
  );
  final recorrencias = criarRecorrencias(
    db,
    conta.sessao,
    orcamento: orcamento,
  );
  final metas = MetaService(dao: db.metaDao, sessao: conta.sessao);
  getIt
    ..registerFactory<CadastroViewModel>(
      () => CadastroViewModel(servico: conta.conta),
    )
    ..registerFactory<EntrarViewModel>(
      () => EntrarViewModel(servico: conta.conta),
    )
    ..registerFactory<MaisViewModel>(
      () => MaisViewModel(servico: conta.conta, recorrencias: recorrencias),
    )
    ..registerFactory<LancamentosViewModel>(
      () => LancamentosViewModel(servico: lancamentos, agora: () => agoraFixo),
    )
    ..registerFactoryParam<LancamentoViewModel, int?, void>(
      (final id, _) => LancamentoViewModel(
        servico: lancamentos,
        id: id,
        agora: () => agoraFixo,
      ),
    )
    ..registerFactory<OrcamentoViewModel>(
      () => OrcamentoViewModel(servico: orcamento, agora: () => agoraFixo),
    )
    ..registerFactory<PainelViewModel>(
      () => PainelViewModel(
        servico: criarAnalise(db, conta.sessao),
        agora: () => agoraFixo,
      ),
    )
    ..registerFactory<AnaliseViewModel>(
      () => AnaliseViewModel(
        servico: criarAnalise(db, conta.sessao),
        agora: () => agoraFixo,
      ),
    )
    ..registerFactoryParam<LimitesViewModel, DateTime?, void>(
      (final competencia, _) => LimitesViewModel(
        servico: orcamento,
        competencia: competencia,
        agora: () => agoraFixo,
      ),
    )
    ..registerFactory<CategoriasViewModel>(
      () => CategoriasViewModel(servico: categorias),
    )
    ..registerFactoryParam<NovaCategoriaViewModel, TipoLancamento?, void>(
      (final tipo, _) =>
          NovaCategoriaViewModel(servico: categorias, tipo: tipo),
    )
    ..registerFactory<RecorrenciasViewModel>(
      () => RecorrenciasViewModel(servico: recorrencias),
    )
    ..registerFactory<NovaRecorrenciaViewModel>(
      () => NovaRecorrenciaViewModel(
        servico: recorrencias,
        agora: () => agoraFixo,
      ),
    )
    ..registerFactory<PendenciasViewModel>(
      () => PendenciasViewModel(servico: recorrencias),
    )
    ..registerFactory<MetasViewModel>(() => MetasViewModel(servico: metas))
    ..registerFactory<NovaMetaViewModel>(
      () => NovaMetaViewModel(servico: metas, agora: () => agoraFixo),
    )
    ..registerFactoryParam<MetaViewModel, int, void>(
      (final id, _) =>
          MetaViewModel(servico: metas, id: id, agora: () => agoraFixo),
    );
}
