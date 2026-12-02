part of '../dependencies.dart';

void _registrarViewModels() {
  getIt
    ..registerFactory<CadastroViewModel>(
      () => CadastroViewModel(servico: getIt<ContaService>()),
    )
    ..registerFactory<EntrarViewModel>(
      () => EntrarViewModel(servico: getIt<ContaService>()),
    )
    ..registerFactory<MaisViewModel>(
      () => MaisViewModel(
        servico: getIt<ContaService>(),
        recorrencias: getIt<RecorrenciaService>(),
      ),
    )
    ..registerFactory<LancamentosViewModel>(
      () => LancamentosViewModel(servico: getIt<LancamentoService>()),
    )
    ..registerFactoryParam<LancamentoViewModel, int?, void>(
      (final id, _) =>
          LancamentoViewModel(servico: getIt<LancamentoService>(), id: id),
    )
    ..registerFactory<OrcamentoViewModel>(
      () => OrcamentoViewModel(servico: getIt<OrcamentoService>()),
    )
    ..registerFactory<PainelViewModel>(
      () => PainelViewModel(servico: getIt<AnaliseService>()),
    )
    ..registerFactory<AnaliseViewModel>(
      () => AnaliseViewModel(servico: getIt<AnaliseService>()),
    )
    ..registerFactoryParam<LimitesViewModel, DateTime?, void>(
      (final competencia, _) => LimitesViewModel(
        servico: getIt<OrcamentoService>(),
        competencia: competencia,
      ),
    )
    ..registerFactory<CategoriasViewModel>(
      () => CategoriasViewModel(servico: getIt<CategoriaService>()),
    )
    ..registerFactoryParam<NovaCategoriaViewModel, TipoLancamento?, void>(
      (final tipo, _) => NovaCategoriaViewModel(
        servico: getIt<CategoriaService>(),
        tipo: tipo,
      ),
    )
    ..registerFactory<RecorrenciasViewModel>(
      () => RecorrenciasViewModel(servico: getIt<RecorrenciaService>()),
    )
    ..registerFactory<NovaRecorrenciaViewModel>(
      () => NovaRecorrenciaViewModel(servico: getIt<RecorrenciaService>()),
    )
    ..registerFactory<PendenciasViewModel>(
      () => PendenciasViewModel(servico: getIt<RecorrenciaService>()),
    )
    ..registerFactory<MetasViewModel>(
      () => MetasViewModel(servico: getIt<MetaService>()),
    )
    ..registerFactory<NovaMetaViewModel>(
      () => NovaMetaViewModel(servico: getIt<MetaService>()),
    )
    ..registerFactoryParam<MetaViewModel, int, void>(
      (final id, _) => MetaViewModel(servico: getIt<MetaService>(), id: id),
    );
}
